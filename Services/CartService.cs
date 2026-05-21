using System.Text.Json;
using ElectroShop.Data;
using ElectroShop.Models;

namespace ElectroShop.Services
{
    /// <summary>
    /// UC-04: Thêm sản phẩm vào giỏ hàng (Session-based).
    /// </summary>
    public class CartService : ICartService
    {
        private const string CartSessionKey = "Cart";
        private readonly IHttpContextAccessor _httpContextAccessor;
        private readonly ApplicationDbContext _db;

        private ISession Session => _httpContextAccessor.HttpContext!.Session;

        public CartService(IHttpContextAccessor httpContextAccessor, ApplicationDbContext db)
        {
            _httpContextAccessor = httpContextAccessor;
            _db = db;
        }

        public List<CartItemViewModel> GetCartItems()
        {
            var json = Session.GetString(CartSessionKey);
            return json == null ? new() : JsonSerializer.Deserialize<List<CartItemViewModel>>(json) ?? new();
        }

        public ServiceResult AddToCart(int productId, int quantity)
        {
            if (quantity <= 0)
                return ServiceResult.Fail("Số lượng phải lớn hơn 0.");

            var product = _db.Products.Find(productId);
            if (product == null || !product.IsActive)
                return ServiceResult.Fail("Sản phẩm không tồn tại.");

            if (product.StockQuantity == 0)
                return ServiceResult.Fail("Sản phẩm đã hết hàng.");

            var cart = GetCartItems();
            var existingItem = cart.FirstOrDefault(x => x.ProductId == productId);
            int totalQty = quantity + (existingItem?.Quantity ?? 0);

            if (totalQty > product.StockQuantity)
            {
                string msg = existingItem != null
                    ? $"Tổng số lượng trong giỏ vượt quá tồn kho (tối đa: {product.StockQuantity}, đã có {existingItem.Quantity} trong giỏ)."
                    : $"Số lượng vượt quá tồn kho (tối đa: {product.StockQuantity}).";
                return ServiceResult.Fail(msg);
            }

            if (existingItem != null)
            {
                existingItem.Quantity = totalQty;
            }
            else
            {
                cart.Add(new CartItemViewModel
                {
                    ProductId = product.ProductId,
                    ProductName = product.Name,
                    ImageUrl = product.ImageUrl,
                    UnitPrice = product.Price,
                    Quantity = quantity
                });
            }

            SaveCart(cart);
            return ServiceResult.Ok("Đã thêm sản phẩm vào giỏ hàng thành công!");
        }

        public ServiceResult UpdateQuantity(int productId, int quantity)
        {
            if (quantity <= 0)
                return ServiceResult.Fail("Số lượng phải lớn hơn 0.");

            var product = _db.Products.Find(productId);
            if (product == null)
                return ServiceResult.Fail("Sản phẩm không tồn tại.");

            if (quantity > product.StockQuantity)
                return ServiceResult.Fail($"Số lượng vượt quá tồn kho (tối đa: {product.StockQuantity}).");

            var cart = GetCartItems();
            var item = cart.FirstOrDefault(x => x.ProductId == productId);
            if (item == null)
                return ServiceResult.Fail("Sản phẩm không có trong giỏ hàng.");

            item.Quantity = quantity;
            SaveCart(cart);
            return ServiceResult.Ok("Đã cập nhật số lượng.");
        }

        public void RemoveItem(int productId)
        {
            var cart = GetCartItems();
            cart.RemoveAll(x => x.ProductId == productId);
            SaveCart(cart);
        }

        public void ClearCart() => Session.Remove(CartSessionKey);
        public int GetItemCount() => GetCartItems().Sum(x => x.Quantity);
        public decimal GetTotal() => GetCartItems().Sum(x => x.SubTotal);

        private void SaveCart(List<CartItemViewModel> cart)
            => Session.SetString(CartSessionKey, JsonSerializer.Serialize(cart));
    }
}
