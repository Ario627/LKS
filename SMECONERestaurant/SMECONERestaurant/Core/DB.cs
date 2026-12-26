using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace  SMECONERestaurant.Core 
{
    public static class DB
    {
        private readonly static string ConnectionString =
            ConfigurationManager.ConnectionStrings["SmekonDb"].ConnectionString;

        public static SqlConnection Open()
        {
            var c = new SqlConnection(ConnectionString);
            c.Open();
            return c;
        }
        
        public static SqlParameter Parameter(string name, object val) => new SqlParameter(name, val ?? DBNull.Value);

        public static DataTable Query(string sql, params SqlParameter[] ps)
        {
            using (var c = Open()) 
            using (var cmd = new SqlCommand(sql, c))
            using (var da = new SqlDataAdapter(cmd))
            {
                cmd.Parameters.AddRange(ps);
                var dt = new DataTable();
                da.Fill(dt);
                return dt;
            }
        }

        public static int Exec(string sql, SqlConnection conn, SqlTransaction tx, params SqlParameter[] ps)
        {
            using (var cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddRange(ps);
                return cmd.ExecuteNonQuery();
            }
            
        }

        public static int Exec(string sql, params SqlParameter[] ps)
        {
            using (var c = Open()) return Exec(sql, c, null, ps);
        }

        public static Object Scalar(string sql, SqlConnection conn = null, SqlTransaction tx = null, params SqlParameter[] ps)
        {
            bool own = (conn == null);
            if (own) conn = Open();
            
            try
            {
                using (var cmd = new SqlCommand(sql, conn, tx))
                {
                    cmd.Parameters.AddRange(ps);
                    var val = cmd.ExecuteScalar();
                    return val == DBNull.Value ? null : val;
                }
            }
            finally{ {if (own) conn.Dispose();}}
        }
        
        
    }
    
    
}