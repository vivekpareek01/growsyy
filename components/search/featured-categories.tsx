"use client";

import { motion } from "framer-motion";
import Link from "next/link";
import { useEffect, useState } from "react";
import { createClient } from "@/lib/supabase/client";
import type { Category } from "@/types";
import { ArrowRight } from "lucide-react";

const iconMap: Record<string, string> = {
  restaurants: "🍽️",
  hotels: "🏨",
  hospitals: "🏥",
  schools: "🎓",
  automobile: "🚗",
  "real-estate": "🏠",
  electronics: "📱",
  fashion: "👕",
  fitness: "💪",
  "beauty-spa": "✨",
  "home-services": "🔧",
  travel: "✈️",
  banks: "🏦",
  shopping: "🛍️",
  entertainment: "🎬",
};

export function FeaturedCategories() {
  const [categories, setCategories] = useState<Category[]>([]);
  const supabase = createClient();

  useEffect(() => {
    const fetchCategories = async () => {
      const { data } = await supabase
        .from("categories")
        .select("*")
        .eq("is_active", true)
        .eq("parent_id", null)
        .order("sort_order")
        .limit(8);
      if (data) setCategories(data);
    };
    fetchCategories();
  }, [supabase]);

  return (
    <section className="py-20 relative overflow-hidden">
      <div className="absolute inset-0 bg-gradient-to-b from-transparent via-growsyy-500/5 to-transparent" />

      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8 relative">
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true }}
          className="text-center mb-12"
        >
          <h2 className="text-3xl sm:text-4xl font-bold mb-4">Browse by Category</h2>
          <p className="text-muted-foreground max-w-2xl mx-auto">
            Explore businesses across 15+ categories. From restaurants to real estate, find exactly what you need.
          </p>
        </motion.div>

        <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 gap-4">
          {categories.map((category, index) => (
            <motion.div
              key={category.id}
              initial={{ opacity: 0, y: 20 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              transition={{ delay: index * 0.05 }}
            >
              <Link href={`/category/${category.slug}`}>
                <div className="group relative overflow-hidden rounded-2xl border border-border/50 bg-card p-6 hover:border-primary/30 hover:shadow-xl hover:-translate-y-1 transition-all duration-300">
                  <div className="text-4xl mb-3">{iconMap[category.slug] || "🏢"}</div>
                  <h3 className="font-semibold text-sm mb-1 group-hover:text-primary transition-colors">
                    {category.name}
                  </h3>
                  <p className="text-xs text-muted-foreground">
                    {category.business_count?.toLocaleString() || 0} listings
                  </p>
                  <div className="absolute top-3 right-3 opacity-0 group-hover:opacity-100 transition-opacity">
                    <ArrowRight className="h-4 w-4 text-primary" />
                  </div>
                </div>
              </Link>
            </motion.div>
          ))}
        </div>

        <div className="text-center mt-10">
          <Link href="/search">
            <span className="inline-flex items-center gap-2 text-sm font-medium text-primary hover:underline">
              View all categories <ArrowRight className="h-4 w-4" />
            </span>
          </Link>
        </div>
      </div>
    </section>
  );
}
