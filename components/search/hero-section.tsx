"use client";

import { useState, useEffect, useRef } from "react";
import { motion, useScroll, useTransform } from "framer-motion";
import { Search, MapPin, TrendingUp, Star, Building2, ArrowRight } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { createClient } from "@/lib/supabase/client";
import type { City, Category } from "@/types";

export function HeroSection() {
  const [searchQuery, setSearchQuery] = useState("");
  const [cityQuery, setCityQuery] = useState("");
  const [suggestions, setSuggestions] = useState<{ businesses: any[]; categories: Category[] }>({ businesses: [], categories: [] });
  const [showSuggestions, setShowSuggestions] = useState(false);
  const [cities, setCities] = useState<City[]>([]);
  const [showCityDropdown, setShowCityDropdown] = useState(false);
  const searchRef = useRef<HTMLDivElement>(null);
  const cityRef = useRef<HTMLDivElement>(null);
  const router = useRouter();
  const supabase = createClient();
  const { scrollY } = useScroll();
  const y = useTransform(scrollY, [0, 500], [0, 150]);
  const opacity = useTransform(scrollY, [0, 300], [1, 0]);

  useEffect(() => {
    const fetchCities = async () => {
      const { data } = await supabase.from("cities").select("*").order("is_featured", { ascending: false }).limit(10);
      if (data) setCities(data);
    };
    fetchCities();
  }, [supabase]);

  useEffect(() => {
    const handleClickOutside = (e: MouseEvent) => {
      if (searchRef.current && !searchRef.current.contains(e.target as Node)) setShowSuggestions(false);
      if (cityRef.current && !cityRef.current.contains(e.target as Node)) setShowCityDropdown(false);
    };
    document.addEventListener("mousedown", handleClickOutside);
    return () => document.removeEventListener("mousedown", handleClickOutside);
  }, []);

  const handleSearch = async (query: string) => {
    setSearchQuery(query);
    if (query.length < 2) {
      setSuggestions({ businesses: [], categories: [] });
      return;
    }

    const [businessesRes, categoriesRes] = await Promise.all([
      supabase.from("businesses").select("id, name, slug, category:categories(name)").eq("status", "approved").ilike("name", `%${query}%`).limit(5),
      supabase.from("categories").select("*").ilike("name", `%${query}%`).limit(3),
    ]);

    setSuggestions({
      businesses: businessesRes.data || [],
      categories: categoriesRes.data || [],
    });
    setShowSuggestions(true);
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (searchQuery.trim()) {
      router.push(`/search?q=${encodeURIComponent(searchQuery)}${cityQuery ? `&city=${encodeURIComponent(cityQuery)}` : ""}`);
    }
  };

  const stats = [
    { icon: Building2, value: "50,000+", label: "Businesses Listed" },
    { icon: MapPin, value: "100+", label: "Cities Covered" },
    { icon: Star, value: "1M+", label: "Reviews" },
    { icon: TrendingUp, value: "500K+", label: "Monthly Users" },
  ];

  return (
    <section className="relative min-h-[90vh] flex items-center justify-center overflow-hidden">
      {/* Background */}
      <motion.div style={{ y, opacity }} className="absolute inset-0 z-0">
        <div className="absolute inset-0 bg-gradient-to-b from-growsyy-900/20 via-background to-background" />
        <div className="absolute inset-0 bg-[radial-gradient(ellipse_at_top_right,_var(--tw-gradient-stops))] from-growsyy-500/10 via-transparent to-transparent" />
        <div className="absolute inset-0 bg-[url('/grid.svg')] opacity-[0.03]" />

        {/* Floating elements */}
        <div className="absolute top-20 left-10 w-72 h-72 bg-growsyy-500/10 rounded-full blur-3xl animate-pulse" />
        <div className="absolute bottom-20 right-10 w-96 h-96 bg-emerald-500/10 rounded-full blur-3xl animate-pulse" style={{ animationDelay: "1s" }} />
      </motion.div>

      <div className="relative z-10 mx-auto max-w-7xl px-4 sm:px-6 lg:px-8 py-20 text-center">
        <motion.div
          initial={{ opacity: 0, y: 30 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.8, ease: "easeOut" }}
        >
          <div className="inline-flex items-center gap-2 rounded-full border border-growsyy-500/20 bg-growsyy-500/10 px-4 py-1.5 text-sm font-medium text-growsyy-400 mb-6">
            <span className="relative flex h-2 w-2">
              <span className="animate-ping absolute inline-flex h-full w-full rounded-full bg-growsyy-400 opacity-75"></span>
              <span className="relative inline-flex rounded-full h-2 w-2 bg-growsyy-500"></span>
            </span>
            Now serving 100+ cities across India
          </div>

          <h1 className="text-4xl sm:text-5xl md:text-7xl font-bold tracking-tight mb-6">
            Discover{" "}
            <span className="gradient-text">Local</span>
            <br />
            Businesses Near You
          </h1>

          <p className="mx-auto max-w-2xl text-lg sm:text-xl text-muted-foreground mb-10 leading-relaxed">
            Find verified restaurants, hotels, hospitals, schools, and more. 
            Read reviews, compare ratings, and connect directly with businesses across India.
          </p>
        </motion.div>

        {/* Search Bar */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.8, delay: 0.2 }}
          className="mx-auto max-w-3xl"
        >
          <form onSubmit={handleSubmit} className="relative">
            <div className="flex flex-col sm:flex-row gap-3 p-2 rounded-2xl bg-card/80 backdrop-blur-xl border border-border/50 shadow-2xl">
              <div ref={searchRef} className="relative flex-1">
                <Search className="absolute left-3 top-1/2 -translate-y-1/2 h-5 w-5 text-muted-foreground" />
                <Input
                  type="text"
                  placeholder="Search businesses, categories..."
                  value={searchQuery}
                  onChange={(e) => handleSearch(e.target.value)}
                  onFocus={() => searchQuery.length >= 2 && setShowSuggestions(true)}
                  className="pl-10 h-12 border-0 bg-transparent text-base focus-visible:ring-0 focus-visible:ring-offset-0"
                />

                {/* Autocomplete Dropdown */}
                {showSuggestions && (suggestions.businesses.length > 0 || suggestions.categories.length > 0) && (
                  <div className="absolute top-full left-0 right-0 mt-2 rounded-xl border border-border/50 bg-popover shadow-2xl overflow-hidden z-50">
                    {suggestions.categories.length > 0 && (
                      <div className="px-3 py-2 text-xs font-semibold text-muted-foreground uppercase tracking-wider bg-muted/50">
                        Categories
                      </div>
                    )}
                    {suggestions.categories.map((cat) => (
                      <Link
                        key={cat.id}
                        href={`/category/${cat.slug}`}
                        onClick={() => setShowSuggestions(false)}
                        className="flex items-center gap-3 px-4 py-2.5 hover:bg-accent transition-colors"
                      >
                        <div className="h-8 w-8 rounded-lg bg-primary/10 flex items-center justify-center">
                          <Search className="h-4 w-4 text-primary" />
                        </div>
                        <span className="text-sm font-medium">{cat.name}</span>
                      </Link>
                    ))}

                    {suggestions.businesses.length > 0 && (
                      <div className="px-3 py-2 text-xs font-semibold text-muted-foreground uppercase tracking-wider bg-muted/50 border-t border-border/50">
                        Businesses
                      </div>
                    )}
                    {suggestions.businesses.map((biz: any) => (
                      <Link
                        key={biz.id}
                        href={`/business/${biz.slug}`}
                        onClick={() => setShowSuggestions(false)}
                        className="flex items-center gap-3 px-4 py-2.5 hover:bg-accent transition-colors"
                      >
                        <div className="h-8 w-8 rounded-lg bg-primary/10 flex items-center justify-center">
                          <Building2 className="h-4 w-4 text-primary" />
                        </div>
                        <div>
                          <span className="text-sm font-medium block">{biz.name}</span>
                          <span className="text-xs text-muted-foreground">{biz.category?.name}</span>
                        </div>
                      </Link>
                    ))}
                  </div>
                )}
              </div>

              <div ref={cityRef} className="relative sm:w-48">
                <MapPin className="absolute left-3 top-1/2 -translate-y-1/2 h-5 w-5 text-muted-foreground" />
                <Input
                  type="text"
                  placeholder="City"
                  value={cityQuery}
                  onChange={(e) => {
                    setCityQuery(e.target.value);
                    setShowCityDropdown(true);
                  }}
                  onFocus={() => setShowCityDropdown(true)}
                  className="pl-10 h-12 border-0 bg-transparent text-base focus-visible:ring-0 focus-visible:ring-offset-0"
                />

                {showCityDropdown && cities.length > 0 && (
                  <div className="absolute top-full left-0 right-0 mt-2 rounded-xl border border-border/50 bg-popover shadow-2xl overflow-hidden z-50 max-h-60 overflow-y-auto">
                    {cities.filter(c => c.name.toLowerCase().includes(cityQuery.toLowerCase())).map((city) => (
                      <button
                        key={city.id}
                        type="button"
                        onClick={() => {
                          setCityQuery(city.name);
                          setShowCityDropdown(false);
                        }}
                        className="w-full flex items-center gap-2 px-4 py-2.5 text-left hover:bg-accent transition-colors"
                      >
                        <MapPin className="h-4 w-4 text-muted-foreground" />
                        <span className="text-sm">{city.name}, {city.state}</span>
                      </button>
                    ))}
                  </div>
                )}
              </div>

              <Button type="submit" size="lg" className="h-12 px-8 bg-gradient-to-r from-growsyy-500 to-emerald-400 hover:opacity-90 shadow-lg shadow-growsyy-500/25">
                <Search className="h-5 w-5 mr-2" />
                Search
              </Button>
            </div>
          </form>
        </motion.div>

        {/* Stats */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.8, delay: 0.4 }}
          className="mt-16 grid grid-cols-2 md:grid-cols-4 gap-6 max-w-3xl mx-auto"
        >
          {stats.map((stat, index) => (
            <motion.div
              key={stat.label}
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: 0.5 + index * 0.1 }}
              className="text-center"
            >
              <div className="inline-flex items-center justify-center h-10 w-10 rounded-xl bg-primary/10 mb-2">
                <stat.icon className="h-5 w-5 text-primary" />
              </div>
              <div className="text-2xl font-bold">{stat.value}</div>
              <div className="text-sm text-muted-foreground">{stat.label}</div>
            </motion.div>
          ))}
        </motion.div>

        {/* CTA */}
        <motion.div
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          transition={{ delay: 0.8 }}
          className="mt-10 flex flex-col sm:flex-row items-center justify-center gap-4"
        >
          <Link href="/search">
            <Button variant="outline" size="lg" className="rounded-full px-8">
              Browse All Businesses <ArrowRight className="ml-2 h-4 w-4" />
            </Button>
          </Link>
          <Link href="/owner/listings/new">
            <Button variant="ghost" size="lg" className="rounded-full px-8 text-growsyy-400 hover:text-growsyy-300 hover:bg-growsyy-500/10">
              List Your Business
            </Button>
          </Link>
        </motion.div>
      </div>
    </section>
  );
}
