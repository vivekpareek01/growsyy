"use client";

import Link from "next/link";
import { Building2, Mail, Phone, MapPin, Facebook, Twitter, Instagram, Linkedin, Youtube } from "lucide-react";

export function Footer() {
  const currentYear = new Date().getFullYear();

  const footerLinks = {
    platform: [
      { label: "About Us", href: "/about" },
      { label: "How It Works", href: "/about#how-it-works" },
      { label: "Pricing", href: "/pricing" },
      { label: "Blog", href: "/blog" },
      { label: "FAQs", href: "/faqs" },
    ],
    business: [
      { label: "List Your Business", href: "/owner/listings/new" },
      { label: "Owner Dashboard", href: "/owner/dashboard" },
      { label: "Advertising", href: "/legal/advertising" },
      { label: "Success Stories", href: "/blog?category=success" },
    ],
    support: [
      { label: "Contact Us", href: "/contact" },
      { label: "Help Center", href: "/faqs" },
      { label: "Community Guidelines", href: "/legal/community-guidelines" },
      { label: "Report Abuse", href: "/contact?subject=report" },
    ],
    legal: [
      { label: "Privacy Policy", href: "/legal/privacy-policy" },
      { label: "Terms of Service", href: "/legal/terms-of-service" },
      { label: "Cookie Policy", href: "/legal/cookie-policy" },
      { label: "GDPR", href: "/legal/gdpr" },
      { label: "CCPA", href: "/legal/ccpa" },
      { label: "Accessibility", href: "/legal/accessibility" },
    ],
  };

  return (
    <footer className="border-t border-border/50 bg-muted/30">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8 py-12 lg:py-16">
        <div className="grid grid-cols-2 md:grid-cols-4 lg:grid-cols-5 gap-8 lg:gap-12">
          {/* Brand Column */}
          <div className="col-span-2 md:col-span-4 lg:col-span-1">
            <Link href="/" className="flex items-center gap-2 mb-4">
              <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-gradient-to-br from-growsyy-500 to-emerald-400 shadow-lg">
                <Building2 className="h-5 w-5 text-white" />
              </div>
              <span className="text-xl font-bold gradient-text">Growsyy</span>
            </Link>
            <p className="text-sm text-muted-foreground mb-4 max-w-xs">
              India&apos;s most trusted local business directory. Connecting communities with verified businesses since 2024.
            </p>
            <div className="flex gap-3">
              {[Facebook, Twitter, Instagram, Linkedin, Youtube].map((Icon, i) => (
                <a
                  key={i}
                  href="#"
                  className="flex h-9 w-9 items-center justify-center rounded-lg bg-background border border-border/50 text-muted-foreground hover:text-primary hover:border-primary/30 transition-all duration-200"
                >
                  <Icon className="h-4 w-4" />
                </a>
              ))}
            </div>
          </div>

          {/* Links Columns */}
          {Object.entries(footerLinks).map(([category, links]) => (
            <div key={category}>
              <h3 className="text-sm font-semibold uppercase tracking-wider mb-4 text-foreground">
                {category}
              </h3>
              <ul className="space-y-2.5">
                {links.map((link) => (
                  <li key={link.href}>
                    <Link
                      href={link.href}
                      className="text-sm text-muted-foreground hover:text-primary transition-colors duration-200"
                    >
                      {link.label}
                    </Link>
                  </li>
                ))}
              </ul>
            </div>
          ))}
        </div>

        {/* Contact Info */}
        <div className="mt-12 pt-8 border-t border-border/50 grid grid-cols-1 md:grid-cols-3 gap-4">
          <div className="flex items-center gap-3 text-sm text-muted-foreground">
            <MapPin className="h-4 w-4 text-primary" />
            <span>Jaipur, Rajasthan, India - 302001</span>
          </div>
          <div className="flex items-center gap-3 text-sm text-muted-foreground">
            <Phone className="h-4 w-4 text-primary" />
            <span>+91 141-XXX-XXXX</span>
          </div>
          <div className="flex items-center gap-3 text-sm text-muted-foreground">
            <Mail className="h-4 w-4 text-primary" />
            <span>support@growsyy.com</span>
          </div>
        </div>

        {/* Bottom Bar */}
        <div className="mt-8 pt-8 border-t border-border/50 flex flex-col md:flex-row items-center justify-between gap-4">
          <p className="text-sm text-muted-foreground">
            &copy; {currentYear} Growsyy Technologies Pvt. Ltd. All rights reserved.
          </p>
          <div className="flex items-center gap-4 text-sm text-muted-foreground">
            <Link href="/legal/refund-policy" className="hover:text-primary transition-colors">Refund Policy</Link>
            <Link href="/legal/cancellation-policy" className="hover:text-primary transition-colors">Cancellation</Link>
            <Link href="/legal/data-deletion" className="hover:text-primary transition-colors">Data Deletion</Link>
            <Link href="/legal/copyright" className="hover:text-primary transition-colors">Copyright</Link>
          </div>
        </div>
      </div>
    </footer>
  );
}
