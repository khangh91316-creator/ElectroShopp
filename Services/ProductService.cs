using ElectroShop.Data;
using ElectroShop.Models;
using Microsoft.EntityFrameworkCore;

namespace ElectroShop.Services
{
    public class ProductService : IProductService
    {
        private readonly ApplicationDbContext _db;

        public ProductService(ApplicationDbContext db) => _db = db;

        public async Task<IEnumerable<Product>> GetAllProductsAsync()
            => await _db.Products.Include(p => p.Category)
                .Where(p => p.IsActive).OrderByDescending(p => p.CreatedAt).ToListAsync();

        public async Task<IEnumerable<Product>> GetProductsByCategoryAsync(int categoryId)
            => await _db.Products.Include(p => p.Category)
                .Where(p => p.IsActive && p.CategoryId == categoryId)
                .OrderByDescending(p => p.CreatedAt).ToListAsync();

        public async Task<Product?> GetProductByIdAsync(int id)
            => await _db.Products.Include(p => p.Category).FirstOrDefaultAsync(p => p.ProductId == id);

        public async Task<IEnumerable<Product>> SearchProductsAsync(string keyword)
            => await _db.Products.Include(p => p.Category)
                .Where(p => p.IsActive && p.Name.Contains(keyword))
                .OrderByDescending(p => p.CreatedAt).ToListAsync();

        public async Task<IEnumerable<Category>> GetAllCategoriesAsync()
            => await _db.Categories.OrderBy(c => c.Name).ToListAsync();
    }
}
