"use client";

import { motion } from "framer-motion";
import Link from "next/link";
import { useEffect, useState } from "react";
import { createClient } from "@/lib/supabase/client";
import type { Business } from "@/types";
import { Star, MapPin, Phone, Eye, BadgeCheck } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import Image from "next/image";

export function TrendingBusinesses() {
  const [businesses, setBusinesses] = useState<Business[]>([]);
  const supabase = createClient();

  useEffect(() => {
    const fetchBusinesses = async () => {
      const { data } = await supabase
        .from("businesses")
        .select(`*, category:categories(name, slug), city:cities(name, slug)`)
        .eq("status", "approved")
        .order("view_count", { ascending: false })
        .limit(6);
      if (data) setBusinesses(data);
    };
    fetchBusinesses();
  }, [supabase]);

  return (
    <section className="py-20 bg-muted/30">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true }}
          className="flex items-end justify-between mb-12"
        >
          <div>
            <h2 className="text-3xl sm:text-4xl font-bold mb-4">Trending Now</h2>
            <p className="text-muted-foreground max-w-xl">
              Most viewed and highly-rated businesses this week. Discover what&apos;s popular in your area.
            </p>
          </div>
          <Link href="/search?sort=trending" className="hidden sm:block">
            <span className="text-sm font-medium text-primary hover:underline">View all trending</span>
          </Link>
        </motion.div>

        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
          {businesses.map((business, index) => (
            <motion.div
              key={business.id}
              initial={{ opacity: 0, y: 20 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              transition={{ delay: index * 0.1 }}
            >
              <Link href={`/business/${business.slug}`}>
                <div className="group relative overflow-hidden rounded-2xl border border-border/50 bg-card hover:shadow-2xl hover:-translate-y-1 transition-all duration-300">
                  {/* Image */}
                  <div className="relative h-48 overflow-hidden">
                    <Image
                      src={business.cover_image || `https://images.unsplash.com/photo-1497366216548-37526070297c?w=600&h=400&fit=crop`}
                      alt={business.name}
                      fill
                      className="object-cover group-hover:scale-105 transition-transform duration-500"
                    />
                    <div className="absolute inset-0 bg-gradient-to-t from-black/60 via-transparent to-transparent" />

                    {business.is_premium && (
                      <Badge variant="premium" className="absolute top-3 left-3">
                        <Star className="h-3 w-3 mr-1 fill-current" /> Premium
                      </Badge>
                    )}
                    {business.is_verified && (
                      <Badge variant="success" className="absolute top-3 right-3">
                        <BadgeCheck className="h-3 w-3 mr-1" /> Verified
                      </Badge>
                    )}

                    <div className="absolute bottom-3 left-3 right-3 flex items-center justify-between">
                      <Badge variant="secondary" className="bg-black/50 text-white border-0 backdrop-blur-sm">
                        {business.category?.name}
                      </Badge>
                      <div className="flex items-center gap-1 text-white text-sm">
                        <Eye className="h-3.5 w-3.5" />
                        {business.view_count?.toLocaleString()}
                      </div>
                    </div>
                  </div>

                  {/* Content */}
                  <div className="p-5">
                    <h3 className="font-semibold text-lg mb-1 group-hover:text-primary transition-colors">
                      {business.name}
                    </h3>
                    <p className="text-sm text-muted-foreground mb-3 line-clamp-2">
                      {business.tagline || business.description}
                    </p>

                    <div className="flex items-center gap-4 text-sm text-muted-foreground">
                      <div className="flex items-center gap-1">
                        <MapPin className="h-3.5 w-3.5" />
                        {business.city?.name}
                      </div>
                      {business.avg_rating > 0 && (
                        <div className="flex items-center gap-1">
                          <Star className="h-3.5 w-3.5 fill-amber-400 text-amber-400" />
                          <span className="font-medium">{business.avg_rating}</span>
                          <span>({business.review_count})</span>
                        </div>
                      )}
                    </div>
                  </div>
                </div>
              </Link>
            </motion.div>
          ))}
        </div>
      </div>
    </section>
  );
}
