using System;
using System.Security.Cryptography;
using System.Text;


namespace SMECONERestaurant.Core
{
    public static class SecurityHelpe
    {   
        public static Guid GenerateSalt()
        {
            return Guid.NewGuid();
        }

        public static byte[] ComputeHash(string password, Guid salt)
        {
            if(password == null) { throw new ArgumentNullException("password"); }

            string payload = salt.ToString("D").ToUpperInvariant() + password;
            byte[] bytes = Encoding.Unicode.GetBytes(payload);

            using(var sha = SHA256.Create())
            {
                return sha.ComputeHash(bytes);
            }

        }

        public static bool VerifyHash(string password, Guid salt, byte[] storedHash)
        {
            if(password == null || storedHash.Length != 32 || storedHash == null)
            {
                return false;
            }

            byte[] hash = ComputeHash(password, salt);
            return AreEqualConstantTime(hash, storedHash);
        }

        private static bool AreEqualConstantTime(byte[] a, byte[] b)
        {
            if (a == null || b == null || a.Length != b.Length )
            {
                return false;
            }

            int diff = 0;
            for(int i = 0; i < a.Length; i++)
            {
                diff |= a[i] ^ b[i];
            }
            return diff == 0;
        }

    }

  


}
