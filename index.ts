import Razorpay from 'razorpay';
import crypto from 'crypto';

const razorpay = new Razorpay({
  key_id: process.env.RAZORPAY_KEY_ID!,
  key_secret: process.env.RAZORPAY_KEY_SECRET!,
});

export { razorpay };

export async function createRazorpayOrder(
  amount: number,
  currency: string = 'INR',
  receipt: string,
  notes?: Record<string, string>
) {
  return razorpay.orders.create({
    amount: amount * 100, // Razorpay expects amount in paise
    currency,
    receipt,
    notes,
  });
}

export async function createRazorpaySubscription(
  planId: string,
  totalCount: number,
  customerNotify: number = 1,
  notes?: Record<string, string>
) {
  return razorpay.subscriptions.create({
    plan_id: planId,
    total_count: totalCount,
    customer_notify: customerNotify,
    notes,
  });
}

export function verifyRazorpaySignature(
  orderId: string,
  paymentId: string,
  signature: string
): boolean {
  const body = orderId + '|' + paymentId;
  const expectedSignature = crypto
    .createHmac('sha256', process.env.RAZORPAY_KEY_SECRET!)
    .update(body)
    .digest('hex');

  return expectedSignature === signature;
}

export function verifyWebhookSignature(
  body: string,
  signature: string
): boolean {
  const expectedSignature = crypto
    .createHmac('sha256', process.env.RAZORPAY_WEBHOOK_SECRET!)
    .update(body)
    .digest('hex');

  return expectedSignature === signature;
}

export function calculateGST(amount: number, rate: number = 18): { baseAmount: number; gstAmount: number; totalAmount: number } {
  const baseAmount = amount;
  const gstAmount = Math.round(baseAmount * (rate / 100) * 100) / 100;
  return {
    baseAmount,
    gstAmount,
    totalAmount: baseAmount + gstAmount,
  };
}

export const PLAN_FEATURES = {
  free: {
    name: 'Free',
    maxListings: 1,
    maxPhotos: 5,
    maxBranches: 1,
    analytics: false,
    priority: false,
    badge: false,
  },
  starter: {
    name: 'Starter',
    maxListings: 3,
    maxPhotos: 15,
    maxBranches: 2,
    analytics: true,
    priority: false,
    badge: false,
  },
  pro: {
    name: 'Pro',
    maxListings: 10,
    maxPhotos: 50,
    maxBranches: 5,
    analytics: true,
    priority: true,
    badge: true,
  },
  premium: {
    name: 'Premium',
    maxListings: 50,
    maxPhotos: 200,
    maxBranches: 20,
    analytics: true,
    priority: true,
    badge: true,
  },
};
