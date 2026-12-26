using System;
using System.Data.SqlClient;

namespace SMECONERestaurant.Core
{
    public static class AuditService
    {

        public static void LogCurrentUser(
            SqlConnection conn,
            SqlTransaction tx,
            string action,
            string entity,
            int? entityId,
            string note)
        {
            Session.RequireLogin();
            Log(conn, tx, Session.EmployeeId, action, entity, entityId, note);
            
        }

        public static void Log(
            SqlConnection conn,
            SqlTransaction tx,
            int employeeId,
            string action,
            string entity,
            int? entityId,
            string note)
        {
            
        }
    }
}
