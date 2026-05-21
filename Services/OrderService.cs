using ElectroShop.Data;
using ElectroShop.Models;
using Microsoft.EntityFrameworkCore;

namespace ElectroShop.Services
{
    /// <summary>
    /// UC-14: Cập nhật trạng thái đơn hàng.
    /// Workflow: Mới → Đang giao → Giao thành công / Giao không thành công → Hoàn tất
    /// </summary>
    public class OrderService : IOrderService
    {
        private readonly ApplicationDbContext _db;

        public OrderService(ApplicationDbContext db) => _db = db;

        public async Task<IEnumerable<Order>> GetAllOrdersAsync()
            => await _db.Orders.Include(o => o.OrderDetails).ThenInclude(d => d.Product)
                .OrderByDescending(o => o.OrderDate).ToListAsync();

        public async Task<Order?> GetOrderByIdAsync(int orderId)
            => await _db.Orders.Include(o => o.OrderDetails).ThenInclude(d => d.Product)
                .FirstOrDefaultAsync(o => o.OrderId == orderId);

        public async Task<ServiceResult> UpdateOrderStatusAsync(int orderId, OrderStatus newStatus)
        {
            var order = await _db.Orders.FindAsync(orderId);
            if (order == null)
                return ServiceResult.Fail("Đơn hàng không tồn tại.");

            if (order.Status == OrderStatus.Completed)
                return ServiceResult.Fail("Đơn hàng đã hoàn tất, không thể thay đổi.");

            if (order.Status == OrderStatus.DeliveredFailed)
                return ServiceResult.Fail("Đơn hàng giao thất bại, không thể chuyển tiếp.");

            var validNextStatuses = GetNextValidStatuses(order.Status);
            if (!validNextStatuses.Contains(newStatus))
                return ServiceResult.Fail($"Không thể chuyển từ \"{GetStatusDisplayName(order.Status)}\" sang \"{GetStatusDisplayName(newStatus)}\".");

            order.Status = newStatus;
            order.UpdatedAt = DateTime.Now;
            await _db.SaveChangesAsync();

            return ServiceResult.Ok($"Đã cập nhật trạng thái thành \"{GetStatusDisplayName(newStatus)}\" thành công!");
        }

        public async Task<int> CreateOrderAsync(CheckoutViewModel model, List<CartItemViewModel> cartItems)
        {
            var order = new Order
            {
                CustomerName = model.CustomerName,
                Phone = model.Phone,
                Address = model.Address,
                Notes = model.Notes,
                TotalAmount = cartItems.Sum(x => x.SubTotal),
                Status = OrderStatus.New,
                OrderDate = DateTime.Now,
                OrderDetails = cartItems.Select(item => new OrderDetail
                {
                    ProductId = item.ProductId,
                    Quantity = item.Quantity,
                    UnitPrice = item.UnitPrice
                }).ToList()
            };

            _db.Orders.Add(order);
            await _db.SaveChangesAsync();

            // Trừ stock sau khi đặt hàng
            foreach (var item in cartItems)
            {
                var product = await _db.Products.FindAsync(item.ProductId);
                if (product != null)
                {
                    product.StockQuantity = Math.Max(0, product.StockQuantity - item.Quantity);
                }
            }
            await _db.SaveChangesAsync();

            return order.OrderId;
        }

        /// <summary>
        /// Trả về danh sách trạng thái hợp lệ tiếp theo.
        /// Shipping có 2 nhánh: DeliveredSuccess hoặc DeliveredFailed.
        /// </summary>
        public List<OrderStatus> GetNextValidStatuses(OrderStatus current) => current switch
        {
            OrderStatus.New => [OrderStatus.Shipping],
            OrderStatus.Shipping => [OrderStatus.DeliveredSuccess, OrderStatus.DeliveredFailed],
            OrderStatus.DeliveredSuccess => [OrderStatus.Completed],
            _ => []
        };

        public string GetStatusDisplayName(OrderStatus status) => status switch
        {
            OrderStatus.New => "Mới",
            OrderStatus.Shipping => "Đang giao",
            OrderStatus.DeliveredSuccess => "Giao thành công",
            OrderStatus.DeliveredFailed => "Giao không thành công",
            OrderStatus.Completed => "Hoàn tất",
            _ => "Không xác định"
        };

        public string GetStatusBadgeClass(OrderStatus status) => status switch
        {
            OrderStatus.New => "es-badge-new",
            OrderStatus.Shipping => "es-badge-ship",
            OrderStatus.DeliveredSuccess => "es-badge-success",
            OrderStatus.DeliveredFailed => "es-badge-fail",
            OrderStatus.Completed => "es-badge-completed",
            _ => ""
        };
    }
}
