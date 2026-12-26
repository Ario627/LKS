using System;
using System.Data;
using SMECONERestaurant.Core;

namespace  SMECONERestaurant.Services
{
    public class AuthService
    {
        public static bool Login(string username, string password)
        {
            Session.Clear();
            if (string.IsNullOrWhiteSpace(username) || string.IsNullOrWhiteSpace(password))
            {
                throw new BusinessException("Masukkan username atau password yaa");
            }

            string cleanUsername = username.Trim();
            const string sql = @"
            SELECT u.UserId, u.EmployeeId, u.Username, u.Salt, u.PasswordHash, u.IsActive as UserActive
                    e.Name, e.IsActive as EmpActive, r.RoleId, r.RoleName
            FROM dbo.[User] u
            JOIN dbo.[Employee] e ON e.UserId = u.UserId
            JOIN dbo.[Role] r ON r.RoleId = e.RoleId
            WHERE UserId = @Username;";
            
            DataTable dt = DB.Query(sql, DB.Parameter("@Username", cleanUsername));
            if (dt.Rows.Count == 0)
            {
                throw new BusinessException("Username atau password salah");
            }
            DataRow row = dt.Rows[0];
            if (!SecurityHelpe.VerifyHash(password, (Guid)row["Salt"], row["PasswordHash"] as byte[]))
            {
                throw new BusinessException("Username atau password salah");
            }

            if (!Convert.ToBoolean(row["UserActive"]) || !Convert.ToBoolean(row["EmpActive"]))
            {
                throw new BusinessException("Akun ini nonaktif");
            }

            Session.Set(
                Convert.ToInt32(row["UserId"]),
                Convert.ToInt32(row["EmployeeId"]),
                row["UserName"].ToString(),
                row["Name"].ToString(),
                Convert.ToInt32(row["RoleId"]),
                row["RoleName"].ToString());

            return true;
        }

        public static void Logout() => Session.Clear();


    }
}