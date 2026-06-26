"use client";

import { motion } from "framer-motion";
import { Search, Building2, Star, Phone } from "lucide-react";

const steps = [
  {
    icon: Search,
    title: "Search",
    description: "Enter what you're looking for and your city. Our smart search finds the best matches instantly.",
    color: "from-blue-500 to-cyan-400",
  },
  {
    icon: Building2,
    title: "Discover",
    description: "Browse detailed listings with photos, services, hours, and verified information.",
    color: "from-growsyy-500 to-emerald-400",
  },
  {
    icon: Star,
    title: "Compare",
    description: "Read authentic reviews, compare ratings, and view photos from real customers.",
    color: "from-amber-500 to-orange-400",
  },
  {
    icon: Phone,
    title: "Connect",
    description: "Call, WhatsApp, or message businesses directly. Book appointments and get quotes.",
    color: "from-violet-500 to-purple-400",
  },
];

export function HowItWorks() {
  return (
    <section className="py-20 bg-muted/30">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true }}
          className="text-center mb-16"
        >
          <h2 className="text-3xl sm:text-4xl font-bold mb-4">How Growsyy Works</h2>
          <p className="text-muted-foreground max-w-2xl mx-auto">
            Finding the perfect local business is just 4 simple steps away. Start your journey today.
          </p>
        </motion.div>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-8">
          {steps.map((step, index) => (
            <motion.div
              key={step.title}
              initial={{ opacity: 0, y: 20 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              transition={{ delay: index * 0.15 }}
              className="relative"
            >
              <div className="text-center">
                <div className={`inline-flex items-center justify-center h-16 w-16 rounded-2xl bg-gradient-to-br ${step.color} shadow-lg mb-6`}>
                  <step.icon className="h-7 w-7 text-white" />
                </div>
                <div className="text-sm font-bold text-primary mb-2">Step {index + 1}</div>
                <h3 className="text-xl font-semibold mb-3">{step.title}</h3>
                <p className="text-muted-foreground text-sm leading-relaxed">{step.description}</p>
              </div>

              {index < steps.length - 1 && (
                <div className="hidden lg:block absolute top-8 left-full w-full h-0.5 bg-gradient-to-r from-border to-transparent" />
              )}
            </motion.div>
          ))}
        </div>
      </div>
    </section>
  );
}
