import Link from "next/link";
import { CircleCheck } from "lucide-react";
import { OrderList } from "@/components/order-list";
import { sampleOrders } from "@/data/orders";

export const metadata = { title: "주문 완료 | 작은 키링 가게" };

// 시안 단계: 결제를 붙이면 방금 결제한 주문을 보여준다.
export default function OrderCompletePage() {
  const [latest, ...rest] = sampleOrders;

  return (
    <div className="max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 py-12 sm:py-16">
      <div className="rounded-2xl bg-secondary/50 px-6 py-12 text-center sm:px-12">
        <CircleCheck className="mx-auto h-12 w-12" strokeWidth={1.5} aria-hidden />
        <h1 className="mt-6 text-3xl sm:text-4xl font-medium tracking-tight text-balance">
          주문이 완료됐어요
        </h1>
        <p className="mt-4 text-muted-foreground leading-relaxed">
          정성껏 포장해서 2~3일 안에 보내드릴게요. 배송 상태는 내 주문에서 볼 수 있어요.
        </p>
        <div className="mt-8 flex flex-col sm:flex-row gap-4 justify-center">
          <Link
            href="/orders"
            className="inline-flex items-center justify-center h-12 px-8 bg-foreground text-background rounded-full text-base font-medium hover:bg-foreground/90 transition-colors"
          >
            내 주문 보기
          </Link>
          <Link
            href="/"
            className="inline-flex items-center justify-center h-12 px-8 border border-border rounded-full text-base font-medium hover:bg-background transition-colors"
          >
            계속 구경하기
          </Link>
        </div>
      </div>

      {latest && (
        <section className="mt-12">
          <h2 className="text-xl font-medium tracking-tight">방금 주문한 키링</h2>
          <div className="mt-4">
            <OrderList orders={[latest]} />
          </div>
        </section>
      )}
      {rest.length > 0 && (
        <section className="mt-12">
          <h2 className="text-xl font-medium tracking-tight">이전 주문</h2>
          <div className="mt-4">
            <OrderList orders={rest} />
          </div>
        </section>
      )}
    </div>
  );
}
