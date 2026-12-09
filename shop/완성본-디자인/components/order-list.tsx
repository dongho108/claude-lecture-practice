import Image from "next/image";
import Link from "next/link";
import { getProduct } from "@/data/products";
import { type Order, shippingLabel } from "@/data/orders";
import { formatPrice } from "@/lib/format";
import { cn } from "@/lib/utils";

export function OrderList({ orders }: { orders: Order[] }) {
  if (orders.length === 0) {
    return (
      <div className="rounded-2xl bg-secondary/50 px-6 py-16 text-center">
        <p className="text-muted-foreground">아직 주문한 키링이 없어요</p>
        <Link
          href="/#products"
          className="mt-6 inline-flex items-center justify-center h-12 px-8 bg-foreground text-background rounded-full text-base font-medium hover:bg-foreground/90 transition-colors"
        >
          키링 구경하기
        </Link>
      </div>
    );
  }

  return (
    <ul className="divide-y divide-border border-y border-border">
      {orders.map((order) => {
        const product = getProduct(order.productSlug);
        return (
          <li key={order.id} className="flex items-center gap-4 py-6 sm:gap-6">
            <div className="relative aspect-square w-20 shrink-0 overflow-hidden rounded-lg bg-secondary sm:w-24">
              {product?.images[0] && (
                <Image src={product.images[0]} alt="" fill sizes="96px" className="object-cover" />
              )}
            </div>
            <div className="min-w-0 flex-1">
              <p className="text-sm text-muted-foreground">
                {order.createdAt.replaceAll("-", ". ")} ·{" "}
                <span className="whitespace-nowrap">주문 번호 {order.id}</span>
              </p>
              <p className="mt-1 text-base font-medium text-foreground truncate">
                {product?.name ?? "삭제된 상품"}
              </p>
              <p className="mt-1 text-base font-semibold">{formatPrice(order.amount)}</p>
            </div>
            <span
              className={cn(
                "shrink-0 rounded-full px-3 py-1.5 text-xs font-medium",
                order.shipping === "delivered"
                  ? "bg-secondary text-muted-foreground"
                  : "bg-foreground text-background",
              )}
            >
              {shippingLabel[order.shipping]}
            </span>
          </li>
        );
      })}
    </ul>
  );
}
