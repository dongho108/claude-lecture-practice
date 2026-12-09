import Link from "next/link";
import { ArrowRightIcon } from "lucide-react";
import { ProductCard } from "@/components/product-card";
import { products } from "@/data/products";

export default function Home() {
  return (
    <>
      <section className="relative overflow-hidden bg-secondary/30">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="py-16 sm:py-20 lg:py-28">
            <div className="max-w-2xl">
              <h1 className="text-4xl sm:text-5xl lg:text-6xl font-medium tracking-tight text-foreground text-balance">
                손으로 하나하나 만든 키링
              </h1>
              <p className="mt-6 text-lg sm:text-xl text-muted-foreground leading-relaxed">
                가방에 달아두면 매일 눈이 가는 작은 소품을 만들어요. 마음에 드는 걸 골라
                바로 주문하세요.
              </p>
              <div className="mt-10 flex flex-col sm:flex-row gap-4">
                <Link
                  href="#products"
                  className="inline-flex items-center justify-center gap-2 h-12 px-8 bg-foreground text-background rounded-full text-base font-medium hover:bg-foreground/90 transition-colors"
                >
                  키링 구경하기
                  <ArrowRightIcon className="h-4 w-4" aria-hidden />
                </Link>
                <Link
                  href="#about"
                  className="inline-flex items-center justify-center gap-2 h-12 px-8 border border-border rounded-full text-base font-medium hover:bg-secondary transition-colors"
                >
                  가게 이야기
                </Link>
              </div>
            </div>
          </div>
        </div>
        <div
          aria-hidden="true"
          className="absolute top-1/2 right-0 -translate-y-1/2 w-1/3 h-full bg-linear-to-l from-secondary/50 to-transparent pointer-events-none hidden lg:block"
        />
      </section>

      <section
        id="products"
        className="scroll-mt-16 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-16 sm:py-24"
      >
        <div className="mb-12">
          <h2 className="text-2xl sm:text-3xl font-medium tracking-tight text-foreground">
            지금 판매 중
          </h2>
          <p className="mt-2 text-muted-foreground">
            사진에 마우스를 올리면 가까이 볼 수 있어요
          </p>
        </div>
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-8">
          {products.map((product, index) => (
            <ProductCard key={product.id} product={product} priority={index < 3} />
          ))}
        </div>
      </section>

      <section id="about" className="scroll-mt-16 bg-secondary/30">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-16 sm:py-24">
          <div className="max-w-2xl mx-auto text-center">
            <h2 className="text-3xl sm:text-4xl font-medium tracking-tight text-foreground">
              가게 이야기
            </h2>
            <p className="mt-6 text-lg text-muted-foreground leading-relaxed">
              작은 작업실에서 털실, 면 끈, 금속 장식으로 키링을 만들어요. 같은 디자인이라도
              손으로 만들어서 하나하나 조금씩 달라요.
            </p>
            <p className="mt-4 text-lg text-muted-foreground leading-relaxed">
              주문해주시면 꼼꼼히 포장해서 2~3일 안에 보내드려요.
            </p>
          </div>
        </div>
      </section>
    </>
  );
}
