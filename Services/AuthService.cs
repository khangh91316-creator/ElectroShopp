using ElectroShop.Data;
using ElectroShop.Models;
using Microsoft.EntityFrameworkCore;

namespace ElectroShop.Services
{
    /// <summary>Authentication: Register, Login, BCrypt password hash.</summary>
    public class AuthService : IAuthService
    {
        private readonly ApplicationDbContext _db;

        public AuthService(ApplicationDbContext db) => _db = db;

        public async Task<ServiceResult> RegisterAsync(RegisterViewModel model)
        {
            if (await _db.Users.AnyAsync(u => u.Email == model.Email))
                return ServiceResult.Fail("Email này đã được sử dụng.");

            var user = new User
            {
                FullName = model.FullName,
                Email = model.Email,
                PasswordHash = BCrypt.Net.BCrypt.HashPassword(model.Password),
                Role = UserRole.Customer,
                CreatedAt = DateTime.Now
            };

            _db.Users.Add(user);
            await _db.SaveChangesAsync();
            return ServiceResult.Ok("Đăng ký thành công!");
        }

        public async Task<User?> LoginAsync(string email, string password)
        {
            var user = await _db.Users.FirstOrDefaultAsync(u => u.Email == email);
            if (user == null) return null;
            if (!BCrypt.Net.BCrypt.Verify(password, user.PasswordHash)) return null;
            return user;
        }

        public async Task<User?> GetUserByIdAsync(int userId)
            => await _db.Users.FindAsync(userId);
    }
}
