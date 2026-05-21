namespace ElectroShop.Models
{
    /// <summary>
    /// Trạng thái đơn hàng:
    /// Mới → Đang giao → Giao thành công / Giao không thành công → Hoàn tất
    /// </summary>
    public enum OrderStatus
    {
        New = 0,
        Shipping = 1,
        DeliveredSuccess = 2,
        DeliveredFailed = 3,
        Completed = 4
    }

    public class CartItemViewModel
    {
        public int ProductId { get; set; }
        public string ProductName { get; set; } = string.Empty;
        public string? ImageUrl { get; set; }
        public decimal UnitPrice { get; set; }
        public int Quantity { get; set; }
        public decimal SubTotal => UnitPrice * Quantity;
    }

    public class CartViewModel
    {
        public List<CartItemViewModel> Items { get; set; } = new();
        public decimal Total => Items.Sum(i => i.SubTotal);
        public int ItemCount => Items.Sum(i => i.Quantity);
    }
}
