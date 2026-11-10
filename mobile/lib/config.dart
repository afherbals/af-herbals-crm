class AppConfig {
  // Same Supabase project as the web CRM (af_herbals_crm).
  static const supabaseUrl = 'https://cfjnaygmbxqrbbxxpbpo.supabase.co';

  // Copy the value of SUPA_KEY from af_herbals_crm_v11.html (the anon/public key).
  static const supabaseAnonKey = 'PASTE_YOUR_SUPABASE_ANON_KEY_HERE';

  // Public URL where you host track.html (same value as Settings -> Tracking URL in the web CRM). Leave '' to skip the link in SMS.
  static const trackingBaseUrl = '';

  static const senderName = 'AF Herbals Pvt Ltd';
  static const senderPhone = '0774663542';
  static const senderAddress = 'Trincomalee';

  static const statuses = ['Pending', 'Confirmed', 'In Transit', 'Delivered', 'Cancelled'];
  static const services = ['Standard', 'Express', 'Same Day'];
  static const payments = ['Unpaid', 'Paid', 'Cash on Delivery'];

  static const districts = [
    'Colombo', 'Gampaha', 'Kalutara', 'Kandy', 'Matale', 'Nuwara Eliya',
    'Galle', 'Matara', 'Hambantota', 'Jaffna', 'Kilinochchi', 'Mannar',
    'Vavuniya', 'Mullaitivu', 'Batticaloa', 'Ampara', 'Trincomalee',
    'Kurunegala', 'Puttalam', 'Anuradhapura', 'Polonnaruwa', 'Badulla',
    'Monaragala', 'Ratnapura', 'Kegalle',
  ];
}
