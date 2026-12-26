namespace SMECONERestaurant.Core
{
    public static class AppConstants
    {
        public const string ExpectedDatabaseName = "SMECONERestaurant2027Lab";
        public static class Roles
        {
            public const string Admin = "Admin";
            public const string Cashier = "Cashier";
            public const string Waiter = "Waiter";
            public const string Chef = "Chef";
            public const string Manager = "Manager";
        }

        public static class Rservation
        {
            public const string Booked = "Booked";
            public const string Seated = "Seated";
            public const string Completed = "Completed";
            public const string Cancelled = "Cancelled";
        }

        public static class OrderTypes
        {
            public const string DineIn = "DineIn";
            public const string Takeway = "Takeway";
        }

        public static class OrderStatus
        {
            public const string Draft = "Draft";
            public const string Pending = "Pending";
            public const string Cooking = "Cooking";
            public const string Ready = "Ready";
            public const string Served = "Served";
            public const string Paid = "Paid";
            public const string Cancelled = "Cancelled";
        }

        public static class DiscountTypes
        {
            public const string Percent = "Percent";
            public const string Fixed = "Fixed";
        }

        public static class MovementTypes
        {
            public const string In = "In";
            public const string Out = "Out";
            public const string Consume = "Consume";
        }

        //ATURAN BISNIS NYA (R03, R06, R07)
        public const int MaxOrderQty = 99;
        public const int MaxPax = 20;
        public const int MinLengthPassword = 8;
        public const int WalkInDurationHours = 2;
        public const decimal TaxRate = 0.10m;
        public const decimal PointSpendStep = 10000m;
        public const decimal ServiceChargeRateDineIn = 0.05m;

    }
}