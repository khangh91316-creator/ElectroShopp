using ElectroShop.Services;
using Microsoft.AspNetCore.Mvc;

namespace ElectroShop.Controllers
{
    public class ProductController : Controller
    {
        private readonly IProductService _productService;
        private readonly ICartService _cartService;

        public ProductController(IProductService productService, ICartService cartService)
        {
            _productService = productService;
            _cartService = cartService;
        }

        public async Task<IActionResult> Index(int? categoryId, string? search)
        {
            ViewBag.Categories = await _productService.GetAllCategoriesAsync();
            ViewBag.CurrentCategory = categoryId;
            ViewBag.CurrentSearch = search;
            ViewBag.CartCount = _cartService.GetItemCount();

            var products = !string.IsNullOrWhiteSpace(search)
                ? await _productService.SearchProductsAsync(search)
                : categoryId.HasValue
                    ? await _productService.GetProductsByCategoryAsync(categoryId.Value)
                    : await _productService.GetAllProductsAsync();

            return View(products);
        }

        public async Task<IActionResult> Detail(int id)
        {
            var product = await _productService.GetProductByIdAsync(id);
            if (product == null) return NotFound();
            ViewBag.CartCount = _cartService.GetItemCount();
            return View(product);
        }
    }
}
