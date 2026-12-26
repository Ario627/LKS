using System;

namespace SMECONERestaurant.Models
{
    public class ModuleItem
    {
        private string Key {get;  set;}
        private string DisplayName {get;  set;}
        private string Category {get;  set;}
        private string[] AllowedRoles {get;  set;}

        public ModuleItem(
            string key,
            string displayName,
            string category,
            params string[] allowedRoles
        )
        {
            Key = key;
            DisplayName = displayName;
            Category = category;
            AllowedRoles = allowedRoles ?? new string[0];
        }

        public bool IsAllowedFor(string RoleName)
        {
            if(RoleName == null || string.IsNullOrEmpty(RoleName))
            {
                return false;
            }

            for (int i = 0; i < AllowedRoles.Length; i++)
            {
                if(string.Equals(AllowedRoles[i], RoleName, StringComparison.OrdinalIgnoreCase))
                {
                    return true;
                }
            }

            return false;
        }

        public override string ToString()
        {
            return string.Format("[{0}], {1}", Category, DisplayName);
        }
    }

    
}