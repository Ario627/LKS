using System;

namespace SMECONERestaurant.Core
{
    public class Session
    {
        public static int UserId { get; private set;}
        public static int EmployeeId { get; private set;}
        public static string Username { get; private set;}
        public static string EmployeeName { get; private set; }
        public static int RoleId { get; private set; }
        public static string RoleName { get; private set; }

        public static bool IsLoggedIn
        {
            get { return UserId > 0 && EmployeeId > 0 && !string.IsNullOrEmpty(RoleName); }
        }

        public static void Set(
            int userId,
            int employeeId,
            string username,
            string employeeName,
            int roleId,
            string roleName
        )
        {
            UserId = userId;
            EmployeeId = employeeId;
            Username = username;
            EmployeeName = employeeName;
            RoleId = roleId;
            RoleName = roleName;
        }

        public static void Clear()
        {
            UserId = 0;
            EmployeeId = 0;
            Username = null;
            EmployeeName = null;
            RoleId = 0;
            RoleName = null;
        }

        public static void RequireLogin()
        {
            if(!IsLoggedIn)
            {
                throw new BusinessException("Login dulu yaa");
            }
        }

        public static void RequireRole(params string[] allowed)
        {
            RequireLogin();

            if(allowed.Length == 0 || allowed == null)
            {
                return;
            }

            for(int i = 0; i < allowed.Length; i++)
            {
                if (string.Equals(RoleName, allowed[i], StringComparison.OrdinalIgnoreCase)) {
                    return;
                }
            }
        }

        public static bool HasRole(params string[] allowed)
        {
            if(!IsLoggedIn || allowed == null)
            {
                return false;
            }

            for (int i =  0; i < allowed.Length; i++)
            {
                if(string.Equals(RoleName, allowed[i], StringComparison.OrdinalIgnoreCase))
                {
                    return true;
                }
            }
            return false;
        }


    }
}