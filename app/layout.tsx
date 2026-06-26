import type { Metadata, Viewport } from "next";
import { Inter, Calistoga } from "next/font/google";
import "@/styles/globals.css";
import { ThemeProvider } from "@/components/shared/theme-provider";
import { Toaster } from "@/components/ui/sonner";
import { CookieConsent } from "@/components/shared/cookie-consent";
import { ChatWidget } from "@/components/ai/chat-widget";
import { Navbar } from "@/components/layout/navbar";
import { Footer } from "@/components/layout/footer";
import { Analytics } from "@vercel/analytics/react";
import { SpeedInsights } from "@vercel/speed-insights/next";

const inter = Inter({ 
  subsets: ["latin"], 
  variable: "--font-inter",
  display: "swap",
});

const calistoga = Calistoga({ 
  weight: "400",
  subsets: ["latin"], 
  variable: "--font-cal",
  display: "swap",
});

export const metadata: Metadata = {
  title: {
    default: "Growsyy - Discover Local Businesses in India",
    template: "%s | Growsyy",
  },
  description: "Find and connect with the best local businesses across India. Restaurants, hotels, hospitals, schools, and more. Verified listings with reviews, photos, and contact details.",
  keywords: ["business directory", "local business", "India", "Rajasthan", "Jaipur", "restaurants", "hotels", "hospitals"],
  authors: [{ name: "Growsyy" }],
  creator: "Growsyy",
  metadataBase: new URL(process.env.NEXT_PUBLIC_APP_URL || "https://growsyy.com"),
  openGraph: {
    type: "website",
    locale: "en_IN",
    url: "/",
    siteName: "Growsyy",
    title: "Growsyy - Discover Local Businesses in India",
    description: "Find and connect with the best local businesses across India.",
  },
  twitter: {
    card: "summary_large_image",
    title: "Growsyy - Discover Local Businesses in India",
    description: "Find and connect with the best local businesses across India.",
  },
  robots: {
    index: true,
    follow: true,
    googleBot: {
      index: true,
      follow: true,
      "max-video-preview": -1,
      "max-image-preview": "large",
      "max-snippet": -1,
    },
  },
  manifest: "/manifest.json",
  icons: {
    icon: "/favicon.ico",
    apple: "/apple-touch-icon.png",
  },
};

export const viewport: Viewport = {
  themeColor: [
    { media: "(prefers-color-scheme: light)", color: "#ffffff" },
    { media: "(prefers-color-scheme: dark)", color: "#0f172a" },
  ],
  width: "device-width",
  initialScale: 1,
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en" suppressHydrationWarning className={`${inter.variable} ${calistoga.variable}`}>
      <body className="min-h-screen bg-background font-sans antialiased">
        <ThemeProvider
          attribute="class"
          defaultTheme="system"
          enableSystem
          disableTransitionOnChange={false}
        >
          <div className="relative flex min-h-screen flex-col">
            <Navbar />
            <main className="flex-1">{children}</main>
            <Footer />
          </div>
          <Toaster position="bottom-right" richColors />
          <CookieConsent />
          <ChatWidget />
          <Analytics />
          <SpeedInsights />
        </ThemeProvider>
      </body>
    </html>
  );
}
