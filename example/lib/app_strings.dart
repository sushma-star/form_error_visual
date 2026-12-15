abstract final class AppStrings {
  static const required = 'This is required';

  static const account = 'Account';
  static const accountTitle = 'Open an account';
  static const name = 'Full name';
  static const email = 'Email';
  static const phone = 'Mobile number';
  static const createAccount = 'Create account';
  static const created = 'Account created';
  static const invalidEmail = 'Enter an email like name@example.com';
  static const invalidPhone = 'Enter a 10 digit number';
  static const emailTaken = 'This email already has an account';
  static const takenEmail = 'taken@example.com';
  static const emailHint = 'Try $takenEmail to see a server error';

  static const payment = 'Payment';
  static const paymentTitle = 'Pay by card';
  static const cardNumber = 'Card number';
  static const cardHolder = 'Name on card';
  static const expiry = 'Expiry';
  static const expiryFormat = 'MM/YY';
  static const cvv = 'CVV';
  static const pay = 'Pay now';
  static const paid = 'Payment successful';
  static const invalidCardNumber = 'Check the card number';
  static const invalidExpiry = 'Use $expiryFormat';
  static const expired = 'Card has expired';
  static const invalidCvv = 'Enter 3 or 4 digits';
  static const declined = 'Your bank declined this card';
  static const declinedCard = '4000 0000 0000 0002';
  static const cardHint = 'Try $declinedCard to see a declined card';

  static const checkout = 'Checkout';
  static const checkoutTitle = 'Delivery checkout';
  static const contact = 'Contact';
  static const address = 'Address';
  static const street = 'House and street';
  static const city = 'City';
  static const pinCode = 'PIN code';
  static const upi = 'UPI ID';
  static const upiFormat = 'name@bank';
  static const next = 'Next';
  static const back = 'Back';
  static const placeOrder = 'Place order';
  static const ordered = 'Order placed';
  static const invalidPinCode = 'Enter a 6 digit PIN code';
  static const invalidUpi = 'Enter a UPI ID like $upiFormat';
  static const noDelivery = 'We do not deliver here yet';
  static const blockedPinCode = '999999';
  static const pinCodeHint = 'Try $blockedPinCode to see a server error';
}
