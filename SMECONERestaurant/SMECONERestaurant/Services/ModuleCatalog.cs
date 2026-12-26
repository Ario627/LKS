using System.Collections.Generic;
using SMECONERestaurant.Core;
using SMECONERestaurant.Models;

namespace SMECONERestaurant.Services
{
    public static class ModuleCatalog
    {
        private static readonly List<ModuleItem> AllModules = new List<ModuleItem>
        {
            new ModuleItem("MASTER_ROLE", "Master Role", "Master", AppConstants.Roles.Admin),
            new ModuleItem("MASTER_EMPLOYEE", "Master Employee", "Master", AppConstants.Roles.Admin),
            new ModuleItem("MASTER_CATEGORY", "Master Category", "Master", AppConstants.Roles.Admin),
            new ModuleItem("MASTER_MEMBER_TIER", "Master MemberTier", "Master", AppConstants.Roles.Admin),
            new ModuleItem("MASTER_CUSTOMER", "Master Customer", "Master", AppConstants.Roles.Admin),
            new ModuleItem("MASTER_MENU", "Master Menu", "Master", AppConstants.Roles.Admin),
            new ModuleItem("MASTER_RESTAURANT_TABLE", "Master RestaurantTable", "Master", AppConstants.Roles.Admin),
            new ModuleItem("MASTER_PAYMENT_METHOD", "Master PaymentMethod", "Master", AppConstants.Roles.Admin),
            new ModuleItem("MASTER_VOUCHER", "Master Voucher", "Master", AppConstants.Roles.Admin),
            new ModuleItem("MASTER_SUPPLIER", "Master Supplier", "Master", AppConstants.Roles.Admin),
            new ModuleItem("MASTER_INGREDIENT", "Master Ingredient", "Master", AppConstants.Roles.Admin),
            new ModuleItem("MASTER_RECIPE", "Master RecipeDetail", "Master", AppConstants.Roles.Admin),
            new ModuleItem("MASTER_MENU", "Master Menu", "Master", AppConstants.Roles.Admin),
            new ModuleItem("MASTER_User", "Akun Pengguna", "Master", AppConstants.Roles.Admin),

            new ModuleItem("RESERVASION", "Denah meja & reservasi", "Operasional", AppConstants.Roles.Cashier, AppConstants.Roles.Admin, AppConstants.Roles.Waiter),
            new ModuleItem("ORDER", "Pesanan & keranjang", "Operasional", AppConstants.Roles.Cashier, AppConstants.Roles.Waiter),
            new ModuleItem("KITCHEN", "Antrean dapur", "Operasional", AppConstants.Roles.Chef),
            new ModuleItem("INVENTORY", "Persediaan & mutasi", "Operasional", AppConstants.Roles.Admin, AppConstants.Roles.Chef, AppConstants.Roles.Manager),
            new ModuleItem("CASHIER", "Kasir & struk", "Operasional", AppConstants.Roles.Cashier),

            new ModuleItem("CATALOG", "Katalog menu", "Laporan", AppConstants.Roles.Admin, AppConstants.Roles.Cashier, AppConstants.Roles.Waiter, AppConstants.Roles.Chef, AppConstants.Roles.Manager),
            new ModuleItem("DASHBOARD", "Dashboard & laporan", "Laporan", AppConstants.Roles.Admin, AppConstants.Roles.Manager),
            new ModuleItem("AUDIT", "Audit & aktivitas", "Laporan", AppConstants.Roles.Admin, AppConstants.Roles.Manager),



        };

        public static List<ModuleItem> GetModuleForRole(string RoleName)
        {
            var result = new List<ModuleItem>();
            if (string.IsNullOrWhiteSpace(RoleName))
            {
                return result;
            }

            for (int i = 0; i < AllModules.Count; i++)
            {
                if (AllModules[i].IsAllowedFor(RoleName))
                {
                    result.Add(AllModules[i]);
                }
                
            }
            return result;
        }

        
    }
}