"use client";

import { motion } from "framer-motion";
import { Star, Quote } from "lucide-react";
import { Avatar, AvatarFallback } from "@/components/ui/avatar";

const testimonials = [
  {
    name: "Rajesh Sharma",
    role: "Restaurant Owner, Jaipur",
    content: "Growsyy transformed my business. Within 3 months of listing, my customer inquiries increased by 200%. The analytics dashboard helps me understand my customers better.",
    rating: 5,
    initials: "RS",
  },
  {
    name: "Priya Patel",
    role: "Home Services, Udaipur",
    content: "As a small business owner, I was skeptical at first. But the verified badge and premium listing features brought me genuine leads. Best investment for my business.",
    rating: 5,
    initials: "PP",
  },
  {
    name: "Amit Kumar",
    role: "Customer, Delhi",
    content: "I found an amazing dentist through Growsyy. The reviews were honest, the booking was seamless, and the verified badge gave me confidence. Highly recommended!",
    rating: 5,
    initials: "AK",
  },
];

export function Testimonials() {
  return (
    <section className="py-20">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true }}
          className="text-center mb-16"
        >
          <h2 className="text-3xl sm:text-4xl font-bold mb-4">What People Say</h2>
          <p className="text-muted-foreground max-w-2xl mx-auto">
            Join thousands of satisfied business owners and customers who trust Growsyy.
          </p>
        </motion.div>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-8">
          {testimonials.map((testimonial, index) => (
            <motion.div
              key={testimonial.name}
              initial={{ opacity: 0, y: 20 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              transition={{ delay: index * 0.15 }}
            >
              <div className="relative rounded-2xl border border-border/50 bg-card p-8 hover:shadow-xl transition-all duration-300 h-full">
                <Quote className="absolute top-6 right-6 h-8 w-8 text-primary/10" />

                <div className="flex gap-1 mb-4">
                  {Array.from({ length: testimonial.rating }).map((_, i) => (
                    <Star key={i} className="h-4 w-4 fill-amber-400 text-amber-400" />
                  ))}
                </div>

                <p className="text-muted-foreground mb-6 leading-relaxed">
                  &ldquo;{testimonial.content}&rdquo;
                </p>

                <div className="flex items-center gap-3">
                  <Avatar className="h-10 w-10">
                    <AvatarFallback className="bg-primary/10 text-primary text-sm font-semibold">
                      {testimonial.initials}
                    </AvatarFallback>
                  </Avatar>
                  <div>
                    <div className="font-semibold text-sm">{testimonial.name}</div>
                    <div className="text-xs text-muted-foreground">{testimonial.role}</div>
                  </div>
                </div>
              </div>
            </motion.div>
          ))}
        </div>
      </div>
    </section>
  );
}
