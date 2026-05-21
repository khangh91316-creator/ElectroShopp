using ElectroShop.Models;

namespace ElectroShop.Services
{
    public interface IProductService
    {
        Task<IEnumerable<Product>> GetAllProductsAsync();
        Task<IEnumerable<Product>> GetProductsByCategoryAsync(int categoryId);
        Task<Product?> GetProductByIdAsync(int id);
        Task<IEnumerable<Product>> SearchProductsAsync(string keyword);
        Task<IEnumerable<Category>> GetAllCategoriesAsync();
    }

    public interface ICartService
    {
        List<CartItemViewModel> GetCartItems();
        ServiceResult AddToCart(int productId, int quantity);
        ServiceResult UpdateQuantity(int productId, int quantity);
        void RemoveItem(int productId);
        void ClearCart();
        int GetItemCount();
        decimal GetTotal();
    }

    public interface IOrderService
    {
        Task<IEnumerable<Order>> GetAllOrdersAsync();
        Task<Order?> GetOrderByIdAsync(int orderId);
        Task<ServiceResult> UpdateOrderStatusAsync(int orderId, OrderStatus newStatus);
        Task<int> CreateOrderAsync(CheckoutViewModel model, List<CartItemViewModel> cartItems);
        List<OrderStatus> GetNextValidStatuses(OrderStatus current);
        string GetStatusDisplayName(OrderStatus status);
        string GetStatusBadgeClass(OrderStatus status);
    }

    public interface IAuthService
    {
        Task<ServiceResult> RegisterAsync(RegisterViewModel model);
        Task<User?> LoginAsync(string email, string password);
        Task<User?> GetUserByIdAsync(int userId);
    }

    public class ServiceResult
    {
        public bool Success { get; set; }
        public string Message { get; set; } = string.Empty;

        public static ServiceResult Ok(string message = "Thành công!")
            => new() { Success = true, Message = message };
        public static ServiceResult Fail(string message)
            => new() { Success = false, Message = message };
    }
}
