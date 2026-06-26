"use client";

import { motion } from "framer-motion";
import Link from "next/link";
import { useEffect, useState } from "react";
import { createClient } from "@/lib/supabase/client";
import type { City } from "@/types";
import { MapPin, Building2, ArrowRight } from "lucide-react";
import Image from "next/image";

export function FeaturedCities() {
  const [cities, setCities] = useState<City[]>([]);
  const supabase = createClient();

  useEffect(() => {
    const fetchCities = async () => {
      const { data } = await supabase
        .from("cities")
        .select("*")
        .eq("is_featured", true)
        .order("business_count", { ascending: false })
        .limit(6);
      if (data) setCities(data);
    };
    fetchCities();
  }, [supabase]);

  return (
    <section className="py-20">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true }}
          className="text-center mb-12"
        >
          <h2 className="text-3xl sm:text-4xl font-bold mb-4">Popular Cities</h2>
          <p className="text-muted-foreground max-w-2xl mx-auto">
            Explore top businesses in major cities across India. From Jaipur to Mumbai, find local gems everywhere.
          </p>
        </motion.div>

        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
          {cities.map((city, index) => (
            <motion.div
              key={city.id}
              initial={{ opacity: 0, scale: 0.95 }}
              whileInView={{ opacity: 1, scale: 1 }}
              viewport={{ once: true }}
              transition={{ delay: index * 0.1 }}
            >
              <Link href={`/city/${city.slug}`}>
                <div className="group relative overflow-hidden rounded-2xl h-64 cursor-pointer">
                  <Image
                    src={city.image_url || `https://images.unsplash.com/photo-1477959858617-67f85cf4f1df?w=600&h=400&fit=crop`}
                    alt={city.name}
                    fill
                    className="object-cover group-hover:scale-110 transition-transform duration-700"
                  />
                  <div className="absolute inset-0 bg-gradient-to-t from-black/80 via-black/30 to-transparent" />

                  <div className="absolute bottom-0 left-0 right-0 p-6">
                    <div className="flex items-center gap-2 text-white/80 text-sm mb-2">
                      <MapPin className="h-4 w-4" />
                      {city.state}
                    </div>
                    <h3 className="text-2xl font-bold text-white mb-1">{city.name}</h3>
                    <div className="flex items-center gap-2 text-white/70 text-sm">
                      <Building2 className="h-4 w-4" />
                      {city.business_count?.toLocaleString() || 0} businesses
                    </div>
                  </div>

                  <div className="absolute top-4 right-4 opacity-0 group-hover:opacity-100 transition-opacity">
                    <div className="h-10 w-10 rounded-full bg-white/20 backdrop-blur-sm flex items-center justify-center">
                      <ArrowRight className="h-5 w-5 text-white" />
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
