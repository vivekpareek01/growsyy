import { HeroSection } from "@/components/search/hero-section";
import { FeaturedCategories } from "@/components/search/featured-categories";
import { TrendingBusinesses } from "@/components/search/trending-businesses";
import { FeaturedCities } from "@/components/search/featured-cities";
import { HowItWorks } from "@/components/search/how-it-works";
import { Testimonials } from "@/components/search/testimonials";
import { CTASection } from "@/components/search/cta-section";
import { FAQSection } from "@/components/search/faq-section";
import { generateMetaTags } from "@/lib/utils";

export const metadata = generateMetaTags({
  title: "Discover Local Businesses in India",
  description: "Find verified restaurants, hotels, hospitals, schools, and more across 100+ cities in India. Read reviews, compare ratings, and connect directly.",
  url: "/",
});

export default function HomePage() {
  return (
    <>
      <HeroSection />
      <FeaturedCategories />
      <TrendingBusinesses />
      <FeaturedCities />
      <HowItWorks />
      <Testimonials />
      <CTASection />
      <FAQSection />
    </>
  );
}
