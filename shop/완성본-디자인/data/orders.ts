// 화면 시안용 임시 주문 데이터. 로그인·결제를 붙이면 데이터베이스의 실제 주문으로 바뀐다.

export type OrderStatus = "pending" | "paid" | "cancelled";
export type ShippingStatus = "preparing" | "shipped" | "delivered";

export type Order = {
  id: string;
  productSlug: string;
  amount: number;
  status: OrderStatus;
  shipping: ShippingStatus;
  createdAt: string; // ISO 날짜
};

export const sampleOrders: Order[] = [
  {
    id: "1024",
    productSlug: "bunny-keyring",
    amount: 15000,
    status: "paid",
    shipping: "preparing",
    createdAt: "2026-11-14",
  },
  {
    id: "1007",
    productSlug: "heart-keyring",
    amount: 12000,
    status: "paid",
    shipping: "delivered",
    createdAt: "2026-10-28",
  },
];

export const shippingLabel: Record<ShippingStatus, string> = {
  preparing: "배송 준비 중",
  shipped: "보냈어요",
  delivered: "도착했어요",
};
