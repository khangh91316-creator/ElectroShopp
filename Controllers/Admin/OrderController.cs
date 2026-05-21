using ElectroShop.Models;
using ElectroShop.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ElectroShop.Controllers.Admin
{
    /// <summary>UC-14: Quản lý đơn hàng cho Admin. Route: /Admin/Order/</summary>
    [Route("Admin/[controller]"), Authorize(Roles = "Admin")]
    public class OrderController : Controller
    {
        private readonly IOrderService _orderService;

        public OrderController(IOrderService orderService) => _orderService = orderService;

        [HttpGet("")]
        public async Task<IActionResult> Index()
        {
            var orders = await _orderService.GetAllOrdersAsync();
            ViewBag.OrderService = _orderService;
            return View("~/Views/Admin/Order/Index.cshtml", orders);
        }

        [HttpGet("Detail/{id}")]
        public async Task<IActionResult> Detail(int id)
        {
            var order = await _orderService.GetOrderByIdAsync(id);
            if (order == null) return NotFound();
            ViewBag.OrderService = _orderService;
            return View("~/Views/Admin/Order/Detail.cshtml", order);
        }

        [HttpPost("UpdateStatus"), ValidateAntiForgeryToken]
        public async Task<IActionResult> UpdateStatus(int orderId, OrderStatus newStatus)
        {
            var result = await _orderService.UpdateOrderStatusAsync(orderId, newStatus);
            TempData["ToastMessage"] = result.Message;
            TempData["ToastType"] = result.Success ? "success" : "danger";
            return RedirectToAction("Index");
        }
    }
}
