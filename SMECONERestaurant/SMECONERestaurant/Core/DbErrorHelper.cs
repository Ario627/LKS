using System;
using System.Data.SqlClient;

namespace SMECONERestaurant.Core
{
    public class DbErrorHelper
    {
        public static string ToUserMessage(Exception ex)
        {
            if (ex == null)
            {
                return "Terjadi kesalahan yang ga di ketahui";
            }
            if(ex is BusinessException)
            {
                return ex.Message;
            }
            SqlException sqlException = ex as SqlException;
            if (sqlException != null) 
            {
                switch(sqlException.Number)
                {
                    //masih bingung di sini
                }
            }

            return "Terjadi kesalahan pada aplikasi :" + sqlException.Message;

        }
        

        

    }
}
