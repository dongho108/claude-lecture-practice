import Image from "next/image";
import Link from "next/link";
import type { Product } from "@/data/products";
import { formatPrice } from "@/lib/format";

export function ProductCard({
  product,
  priority = false,
}: {
  product: Product;
  priority?: boolean;
}) {
  const [primaryImage, secondaryImage] = product.images;
  const soldOut = product.stock <= 0;

  return (
    <Link href={`/product/${product.slug}`} className="group">
      <div className="relative aspect-square bg-secondary rounded-2xl overflow-hidden mb-4">
        {primaryImage && (
          <Image
            src={primaryImage}
            alt={product.name}
            fill
            sizes="(max-width: 640px) 100vw, (max-width: 1024px) 50vw, 33vw"
            className={`object-cover transition-opacity duration-500 ${secondaryImage ? "group-hover:opacity-0" : ""}`}
            loading={priority ? "eager" : "lazy"}
            fetchPriority={priority ? "high" : "auto"}
          />
        )}
        {secondaryImage && (
          <Image
            src={secondaryImage}
            alt=""
            fill
            sizes="(max-width: 640px) 100vw, (max-width: 1024px) 50vw, 33vw"
            className="object-cover opacity-0 transition-opacity duration-500 group-hover:opacity-100"
          />
        )}
        {soldOut && (
          <span className="absolute left-4 top-4 rounded-full bg-background/90 px-3 py-1.5 text-xs font-medium backdrop-blur-sm">
            품절
          </span>
        )}
      </div>
      <div className="space-y-1">
        <h3 className="text-base font-medium text-foreground">{product.name}</h3>
        <p
          className={
            soldOut
              ? "text-base font-medium text-muted-foreground"
              : "text-base font-semibold text-foreground"
          }
        >
          {soldOut ? "품절" : formatPrice(product.price)}
        </p>
      </div>
    </Link>
  );
}
