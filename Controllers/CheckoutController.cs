using ElectroShop.Models;
using ElectroShop.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ElectroShop.Controllers
{
    [Authorize]
    public class CheckoutController : Controller
    {
        private readonly ICartService _cartService;
        private readonly IOrderService _orderService;

        public CheckoutController(ICartService cartService, IOrderService orderService)
        {
            _cartService = cartService;
            _orderService = orderService;
        }

        public IActionResult Index()
        {
            var cartItems = _cartService.GetCartItems();
            if (!cartItems.Any())
            {
                TempData["ToastMessage"] = "Giỏ hàng trống. Vui lòng thêm sản phẩm trước khi đặt hàng.";
                TempData["ToastType"] = "danger";
                return RedirectToAction("Index", "Cart");
            }
            return View(new CheckoutViewModel { CartItems = cartItems });
        }

        [HttpPost, ValidateAntiForgeryToken]
        public async Task<IActionResult> PlaceOrder(CheckoutViewModel model)
        {
            var cartItems = _cartService.GetCartItems();
            model.CartItems = cartItems;

            if (!cartItems.Any()) return RedirectToAction("Index", "Cart");
            if (!ModelState.IsValid) return View("Index", model);

            try
            {
                var orderId = await _orderService.CreateOrderAsync(model, cartItems);
                _cartService.ClearCart();
                return RedirectToAction("Confirmation", new { orderId });
            }
            catch
            {
                TempData["ToastMessage"] = "Có lỗi xảy ra khi đặt hàng. Vui lòng thử lại.";
                TempData["ToastType"] = "danger";
                return View("Index", model);
            }
        }

        public async Task<IActionResult> Confirmation(int orderId)
        {
            var order = await _orderService.GetOrderByIdAsync(orderId);
            if (order == null) return NotFound();
            return View(order);
        }
    }
}
