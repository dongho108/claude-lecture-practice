import Link from "next/link";
import { notFound } from "next/navigation";
import { Suspense } from "react";
import { getProduct, products } from "@/data/products";
import { formatPrice } from "@/lib/format";
import { MediaGallery } from "./media-gallery";

export function generateStaticParams() {
  return products.map((p) => ({ slug: p.slug }));
}

export async function generateMetadata({ params }: PageProps<"/product/[slug]">) {
  const { slug } = await params;
  const product = getProduct(slug);
  return { title: product ? `${product.name} | 작은 키링 가게` : "작은 키링 가게" };
}

export default function ProductPage({ params }: PageProps<"/product/[slug]">) {
  return (
    <Suspense fallback={<ProductSkeleton />}>
      <ProductDetails params={params} />
    </Suspense>
  );
}

function ProductSkeleton() {
  return (
    <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
      <div className="mb-6 h-5 w-40 animate-pulse rounded bg-secondary" />
      <div className="lg:grid lg:grid-cols-2 lg:gap-16">
        <div className="aspect-square animate-pulse rounded-2xl bg-secondary" />
        <div className="mt-8 lg:mt-0 space-y-6">
          <div className="h-12 w-3/4 animate-pulse rounded bg-secondary" />
          <div className="h-14 w-full animate-pulse rounded-full bg-secondary" />
        </div>
      </div>
    </div>
  );
}

async function ProductDetails({ params }: Pick<PageProps<"/product/[slug]">, "params">) {
  const { slug } = await params;
  const product = getProduct(slug);
  if (!product) notFound();

  const soldOut = product.stock <= 0;

  return (
    <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
      <nav aria-label="현재 위치" className="mb-6 text-sm text-muted-foreground">
        <Link href="/" className="hover:text-foreground transition-colors">
          홈
        </Link>
        <span className="mx-2" aria-hidden>
          /
        </span>
        <span className="text-foreground">{product.name}</span>
      </nav>

      <div className="lg:grid lg:grid-cols-2 lg:gap-16">
        <MediaGallery images={product.images} productName={product.name} />

        <div className="mt-8 lg:mt-0 space-y-8">
          <h1 className="text-4xl font-medium tracking-tight text-foreground lg:text-5xl text-balance">
            {product.name}
          </h1>

          <p className="text-muted-foreground leading-relaxed whitespace-pre-line">
            {product.description}
          </p>

          <div className="space-y-2">
            <span className="text-3xl font-semibold tracking-tight">
              {formatPrice(product.price)}
            </span>
            <p className="text-sm text-muted-foreground">
              배송비 포함 · 주문 후 2~3일 안에 보내드려요
            </p>
          </div>

          {soldOut ? (
            <button
              type="button"
              disabled
              className="w-full h-14 bg-foreground text-background py-4 px-8 rounded-full text-base font-medium tracking-wide disabled:opacity-50 disabled:cursor-not-allowed"
            >
              품절됐어요
            </button>
          ) : (
            <Link
              href={`/checkout/${product.slug}`}
              className="flex w-full h-14 items-center justify-center bg-foreground text-background py-4 px-8 rounded-full text-base font-medium tracking-wide hover:bg-foreground/90 transition-colors"
            >
              바로 구매
            </Link>
          )}
        </div>
      </div>
    </div>
  );
}
