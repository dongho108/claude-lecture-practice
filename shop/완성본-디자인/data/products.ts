// 임시 상품 데이터. 나중에 데이터베이스(Supabase)로 옮긴다.
// 사진 출처는 data/image-sources.md 참고.

export type Product = {
  id: string;
  slug: string;
  name: string;
  description: string;
  price: number; // 원 단위, 배송비 포함
  images: string[];
  stock: number; // 0이면 품절
};

export const products: Product[] = [
  {
    id: "1",
    slug: "bunny-keyring",
    name: "몽글 토끼 키링",
    description:
      "보들보들한 털실로 하나하나 손으로 만든 토끼 키링이에요. 체크 치마와 반짝이 리본이 포인트예요. 가방이나 파우치에 달아두면 귀여워요.",
    price: 15000,
    images: [
      "/images/products/bunny-keyring-1.jpg",
      "/images/products/bunny-keyring-2.jpg",
    ],
    stock: 5,
  },
  {
    id: "2",
    slug: "heart-keyring",
    name: "앤티크 하트 키링",
    description:
      "덩굴무늬를 새긴 구리빛 하트 키링이에요. 쓸수록 자연스럽게 색이 깊어져요. 선물용으로도 좋아요.",
    price: 12000,
    images: [
      "/images/products/heart-keyring-1.jpg",
      "/images/products/heart-keyring-2.jpg",
    ],
    stock: 8,
  },
  {
    id: "3",
    slug: "macrame-keyring",
    name: "마크라메 우드볼 키링",
    description:
      "면 끈을 한 땀씩 매듭지어 만든 마크라메 키링이에요. 나무 구슬 두 개와 술 장식이 들어가요. 색은 연핑크예요.",
    price: 13000,
    images: [
      "/images/products/macrame-keyring-1.jpg",
      "/images/products/macrame-keyring-2.jpg",
    ],
    stock: 0,
  },
];

export function getProduct(slug: string): Product | undefined {
  return products.find((p) => p.slug === slug);
}
