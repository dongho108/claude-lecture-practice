"use client";

import Image from "next/image";
import { useState } from "react";
import { cn } from "@/lib/utils";

export function MediaGallery({ images, productName }: { images: string[]; productName: string }) {
  const [selectedIndex, setSelectedIndex] = useState(0);

  if (images.length === 0) {
    return (
      <div className="aspect-square bg-secondary rounded-2xl flex items-center justify-center lg:sticky lg:top-24 lg:self-start">
        <p className="text-muted-foreground">사진이 아직 없어요</p>
      </div>
    );
  }

  return (
    <div className="flex flex-col gap-4 lg:sticky lg:top-24 lg:self-start">
      <div className="relative aspect-square overflow-hidden rounded-2xl bg-secondary">
        <Image
          src={images[selectedIndex]}
          alt={`${productName} 사진 ${selectedIndex + 1}`}
          fill
          sizes="(max-width: 1024px) 100vw, 50vw"
          className="object-cover"
          loading="eager"
          fetchPriority="high"
        />
      </div>

      {images.length > 1 && (
        <div className="flex gap-3 overflow-x-auto p-2 -m-2">
          {images.map((image, index) => (
            <button
              key={image}
              type="button"
              onClick={() => setSelectedIndex(index)}
              aria-label={`${index + 1}번째 사진 보기`}
              aria-current={selectedIndex === index}
              className={cn(
                "relative aspect-square w-20 shrink-0 overflow-hidden rounded-lg transition-all duration-200",
                selectedIndex === index
                  ? "ring-2 ring-foreground ring-offset-2 ring-offset-background"
                  : "opacity-60 hover:opacity-100",
              )}
            >
              <Image src={image} alt="" fill sizes="80px" className="object-cover" />
            </button>
          ))}
        </div>
      )}
    </div>
  );
}
