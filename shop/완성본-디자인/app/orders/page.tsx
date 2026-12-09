import { OrderList } from "@/components/order-list";
import { sampleOrders } from "@/data/orders";

export const metadata = { title: "내 주문 | 작은 키링 가게" };

// 시안 단계: 임시 주문을 보여준다. 로그인을 붙이면 내 주문만 보인다.
export default function OrdersPage() {
  return (
    <div className="max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 py-12 sm:py-16">
      <h1 className="text-3xl sm:text-4xl font-medium tracking-tight">내 주문</h1>
      <p className="mt-2 text-muted-foreground">지금까지 주문한 키링과 배송 상태예요</p>
      <div className="mt-10">
        <OrderList orders={sampleOrders} />
      </div>
    </div>
  );
}
