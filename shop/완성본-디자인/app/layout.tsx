import type { Metadata } from "next";
import localFont from "next/font/local";
import Link from "next/link";
import { ReceiptText } from "lucide-react";
import "./globals.css";

const pretendard = localFont({
  src: "./fonts/PretendardVariable.woff2",
  variable: "--font-pretendard",
  weight: "45 920",
  display: "swap",
});

export const metadata: Metadata = {
  title: "작은 키링 가게",
  description: "손으로 하나하나 만든 키링을 파는 작은 가게",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="ko" className={pretendard.variable}>
      <body className="font-sans antialiased break-keep">
        <div className="flex min-h-screen flex-col">
          <header className="sticky top-0 z-50 border-b border-border bg-background/80 backdrop-blur-md">
            <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
              <div className="flex items-center justify-between h-16">
                <Link href="/" className="text-xl font-bold tracking-tight">
                  작은 키링 가게
                </Link>
                <Link
                  href="/orders"
                  className="inline-flex items-center gap-2 rounded-full px-3 py-2 text-sm font-medium text-muted-foreground hover:bg-secondary hover:text-foreground transition-colors"
                >
                  <ReceiptText className="h-4 w-4" aria-hidden />
                  내 주문
                </Link>
              </div>
            </div>
          </header>

          <main className="flex-1">{children}</main>

          <footer className="border-t border-border bg-background">
            <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
              <div className="py-12 sm:py-16">
                <Link href="/" className="text-xl font-bold text-foreground">
                  작은 키링 가게
                </Link>
                <p className="mt-4 max-w-xs text-sm text-muted-foreground leading-relaxed">
                  손으로 하나하나 만든 키링을 팔아요. 주문 후 2~3일 안에 보내드려요.
                </p>
              </div>
              <div className="py-6 border-t border-border">
                <p className="text-sm text-muted-foreground">&copy; 작은 키링 가게</p>
              </div>
            </div>
          </footer>
        </div>
      </body>
    </html>
  );
}
