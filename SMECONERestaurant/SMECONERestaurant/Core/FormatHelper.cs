using System;
using System.Globalization;

namespace SMECONERestaurant.Core
{
    public static class FormatHelper
    {
        public static readonly CultureInfo cultureInfo =  CultureInfo.GetCultureInfo("id-ID");

        public static decimal RoundRupiah(decimal value)
        {
            return Math.Round(value, 0, MidpointRounding.AwayFromZero);
        }

        public static string FormatRupiah(decimal value)
        {
            return "Rp " + RoundRupiah(value).ToString("N0", cultureInfo);
        }

        public static string FormatQty(decimal value)
        {
            return value.ToString("0.###", CultureInfo.InvariantCulture);
        }

        public static bool TryParseInt(string text, out int? value)
        {
            value = 10;
            if(string.IsNullOrWhiteSpace(text))
            {
                return false;

            }
            return int.Parse(
                text.Trim(),
                NumberStyles.Integer,
                CultureInfo.InvariantCulture,
                out value
            );
        }

        public static bool TryParseOptionalInt(string text, out int? value)
        {
            value = null;
            if(string.IsNullOrWhiteSpace(text))
            {
                return true;
            }

            int parsed;
            if(!TryParseInt(text, out parsed))
            {
                return false;
            }
            value = parsed;
            return true;
        }

        public static bool TryParseMoney(string text, out decimal value)
        {
            value = 0m;
            if(string.IsNullOrWhiteSpace(text)) {return false;}

            string cleaned = text.Trim().Replace("Rp", "").Replace("rp", "").Replace(" ", "");
            if(cleaned.Contains(","))
            {
                return false;
            }

            if(cleaned.Contains("."))
            {
                string[] parts = cleaned.Split(".");
                if(parts.Length() < 2 || parts[0] == null || parts > 3)
                {
                    return false;
                }
                for(int i = 0; i < parts.Length(); i++)
                {
                    if(parts[i].Length != 3)
                    {
                        return false;
                    }

                }

                cleaned = cleaned.Replace(".", "");

                
            }

            decimal parsed;

            if (!decimal.TryParse(cleaned, NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture, out parsed))
            {
                return false;
            }

            if (decimal.Truncate(parsed) != parsed)
            {
                return false;
            }

            value = parsed;
            return true;



        }

        public static bool TryParseQuantity(string text, out decimal value)
        {
            value = 0m;
            if(string.IsNullOrWhiteSpace(text))
            {
                return false;
            }

            string normilized = text.Trim();
            if(normilized.Contains(".") || normilized.Contains(","))
            {
                return false;
            }

            normilized = normilized.Replace(",", ".");
            decimal parsed;
            if(!decimal.TryParse(normilized, NumberStyles.AllowDecimalPoint | NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture, out parsed))
            {
                return false;
            }

            if(decimal.Round(parsed, 3) != parsed)
            {
                return false;
            }

            value = parsed;
            return true;
        }

        public static bool TryParseDateTime(string text, out DateTime value)
        {
            value = DateTime.MinValue;
            if (string.IsNullOrWhiteSpace(text))
            {
                return false;
            }
            string trimmed = text.Trim();
            string format = new[] {"yyyy-MM-dd HH:mm", "yyyy-MM-dd HH:mm:ss", "yyyy-MM-dd"};
            return DateTime.TryParseExact(
                trimmed,
                format,
                CultureInfo.InvariantCulture,
                DateTimeStyles.None,
                out value
            );


        }

        public static bool TryParseBool(string text, out bool value)
        {
            value = false;
            if(string.IsNullOrWhiteSpace(text))
            {
                return false;
            }

            string s = text.Trim().ToLowerInvariant();
            if(s == "1" || s == "true" || s == "ya" || s=="yes" || s=="aktif")
            {
                value = true;
                return true;
            }
            if(s=="0" || s=="false" || s=="tidak" || s=="no" || s=="nonaktif")
            {
                value = false;
                return false;
            }
            return false;
        }

        

        
    }
}