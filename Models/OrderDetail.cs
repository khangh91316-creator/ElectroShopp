using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace ElectroShop.Models
{
    public class OrderDetail
    {
        [Key]
        public int OrderDetailId { get; set; }

        [Required]
        public int OrderId { get; set; }

        [Required]
        public int ProductId { get; set; }

        [Required]
        [Range(1, int.MaxValue, ErrorMessage = "Số lượng phải lớn hơn 0")]
        public int Quantity { get; set; }

        /// <summary>
        /// Giá tại thời điểm đặt hàng. UC-04 BR5: snapshot giá khi thêm giỏ.
        /// </summary>
        [Required]
        [Column(TypeName = "decimal(18,0)")]
        public decimal UnitPrice { get; set; }

        // Computed property — không lưu DB
        [NotMapped]
        public decimal SubTotal => Quantity * UnitPrice;

        // Navigation
        [ForeignKey("OrderId")]
        public Order? Order { get; set; }

        [ForeignKey("ProductId")]
        public Product? Product { get; set; }
    }
}
