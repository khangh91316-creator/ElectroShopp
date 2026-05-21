using ElectroShop.Models;
using ElectroShop.Services;
using Microsoft.AspNetCore.Mvc;

namespace ElectroShop.Controllers
{
    public class CartController : Controller
    {
        private readonly ICartService _cartService;

        public CartController(ICartService cartService) => _cartService = cartService;

        public IActionResult Index()
        {
            var model = new CartViewModel { Items = _cartService.GetCartItems() };
            return View(model);
        }

        [HttpPost, ValidateAntiForgeryToken]
        public IActionResult AddToCart(int productId, int quantity)
        {
            var result = _cartService.AddToCart(productId, quantity);
            TempData["ToastMessage"] = result.Message;
            TempData["ToastType"] = result.Success ? "success" : "danger";
            return RedirectToAction("Detail", "Product", new { id = productId });
        }

        [HttpPost, ValidateAntiForgeryToken]
        public IActionResult UpdateQuantity(int productId, int quantity)
        {
            var result = _cartService.UpdateQuantity(productId, quantity);
            TempData["ToastMessage"] = result.Message;
            TempData["ToastType"] = result.Success ? "success" : "danger";
            return RedirectToAction("Index");
        }

        [HttpPost, ValidateAntiForgeryToken]
        public IActionResult RemoveItem(int productId)
        {
            _cartService.RemoveItem(productId);
            TempData["ToastMessage"] = "Đã xóa sản phẩm khỏi giỏ hàng.";
            TempData["ToastType"] = "success";
            return RedirectToAction("Index");
        }

        [HttpGet]
        public IActionResult GetCartCount() => Json(new { count = _cartService.GetItemCount() });
    }
}
