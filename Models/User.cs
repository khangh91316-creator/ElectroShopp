using System.ComponentModel.DataAnnotations;

namespace ElectroShop.Models
{
    /// <summary>Phân quyền: Customer mua hàng, Admin quản trị.</summary>
    public enum UserRole { Customer = 0, Admin = 1 }

    public class User
    {
        [Key]
        public int UserId { get; set; }

        [Required, StringLength(100)]
        public string FullName { get; set; } = string.Empty;

        [Required, EmailAddress, StringLength(200)]
        public string Email { get; set; } = string.Empty;

        [Required]
        public string PasswordHash { get; set; } = string.Empty;

        public UserRole Role { get; set; } = UserRole.Customer;

        public DateTime CreatedAt { get; set; } = DateTime.Now;
    }
}
