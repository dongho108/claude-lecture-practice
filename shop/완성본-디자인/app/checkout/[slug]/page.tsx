import Image from "next/image";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Suspense } from "react";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { getProduct, products } from "@/data/products";
import { formatPrice } from "@/lib/format";

export function generateStaticParams() {
  return products.filter((p) => p.stock > 0).map((p) => ({ slug: p.slug }));
}

export const metadata = { title: "주문하기 | 작은 키링 가게" };

// 시안 단계: 입력칸과 버튼 모양만 있다. 로그인(/build)과 결제(/pay)를 붙이면 실제로 동작한다.
export default function CheckoutPage({ params }: PageProps<"/checkout/[slug]">) {
  return (
    <Suspense
      fallback={
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 sm:py-12">
          <div className="h-10 w-40 animate-pulse rounded bg-secondary" />
          <div className="mt-10 h-96 animate-pulse rounded-2xl bg-secondary" />
        </div>
      }
    >
      <Checkout params={params} />
    </Suspense>
  );
}

async function Checkout({ params }: Pick<PageProps<"/checkout/[slug]">, "params">) {
  const { slug } = await params;
  const product = getProduct(slug);
  if (!product || product.stock <= 0) notFound();

  return (
    <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 sm:py-12">
      <nav aria-label="현재 위치" className="mb-6 text-sm text-muted-foreground">
        <Link href={`/product/${product.slug}`} className="hover:text-foreground transition-colors">
          ← {product.name}
        </Link>
      </nav>

      <h1 className="text-3xl sm:text-4xl font-medium tracking-tight">주문하기</h1>

      <div className="mt-10 lg:grid lg:grid-cols-[1fr_380px] lg:gap-16">
        <form id="checkout-form" action="/orders/complete" className="space-y-10">
          <section className="space-y-6">
            <h2 className="text-xl font-medium tracking-tight">받는 분</h2>
            <div className="space-y-2">
              <Label htmlFor="name">이름</Label>
              <Input id="name" name="name" autoComplete="name" placeholder="홍길동" className="h-12" required />
            </div>
            <div className="space-y-2">
              <Label htmlFor="phone">연락처</Label>
              <Input
                id="phone"
                name="phone"
                type="tel"
                inputMode="tel"
                autoComplete="tel"
                placeholder="010-1234-5678"
                className="h-12"
                required
              />
            </div>
          </section>

          <section className="space-y-6">
            <h2 className="text-xl font-medium tracking-tight">배송지</h2>
            <div className="space-y-2">
              <Label htmlFor="address">주소</Label>
              <Input
                id="address"
                name="address"
                autoComplete="street-address"
                placeholder="서울시 마포구 ..."
                className="h-12"
                required
              />
            </div>
            <div className="space-y-2">
              <Label htmlFor="address2">상세 주소</Label>
              <Input
                id="address2"
                name="address2"
                autoComplete="address-line2"
                placeholder="101동 202호"
                className="h-12"
              />
            </div>
          </section>

          <button
            type="submit"
            className="w-full h-14 bg-foreground text-background py-4 px-8 rounded-full text-base font-medium tracking-wide hover:bg-foreground/90 transition-colors lg:hidden"
          >
            {formatPrice(product.price)} 결제하기
          </button>
        </form>

        <aside className="mt-12 lg:mt-0 lg:sticky lg:top-24 lg:self-start">
          <div className="rounded-2xl border border-border p-6">
            <h2 className="text-xl font-medium tracking-tight">주문 상품</h2>
            <div className="mt-6 flex items-center gap-4">
              <div className="relative aspect-square w-20 shrink-0 overflow-hidden rounded-lg bg-secondary">
                <Image src={product.images[0]} alt="" fill sizes="80px" className="object-cover" />
              </div>
              <div>
                <p className="font-medium">{product.name}</p>
                <p className="mt-1 text-sm text-muted-foreground">1개</p>
              </div>
            </div>
            <dl className="mt-6 space-y-3 border-t border-border pt-6 text-sm">
              <div className="flex justify-between">
                <dt className="text-muted-foreground">상품 금액</dt>
                <dd>{formatPrice(product.price)}</dd>
              </div>
              <div className="flex justify-between">
                <dt className="text-muted-foreground">배송비</dt>
                <dd>무료</dd>
              </div>
              <div className="flex justify-between border-t border-border pt-3 text-base font-semibold">
                <dt>결제 금액</dt>
                <dd>{formatPrice(product.price)}</dd>
              </div>
            </dl>
            <button
              type="submit"
              form="checkout-form"
              className="mt-6 hidden w-full h-14 bg-foreground text-background py-4 px-8 rounded-full text-base font-medium tracking-wide hover:bg-foreground/90 transition-colors lg:block"
            >
              {formatPrice(product.price)} 결제하기
            </button>
            <p className="mt-4 text-xs text-muted-foreground leading-relaxed">
              구글 계정으로 로그인한 뒤 토스페이먼츠로 결제해요.
            </p>
          </div>
        </aside>
      </div>
    </div>
  );
}
