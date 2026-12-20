import type { Metadata } from "next";
import "./globals.css";
export const metadata: Metadata = { title: "Secret Santa 🎅", description: "A private online Secret Santa gift exchange." };
export default function RootLayout({children}:{children:React.ReactNode}) {
 return <html lang="en"><body><header className="top"><a href="/" className="brand">🎅 Secret Santa</a><span>Make the season a little more magical</span></header>{children}<footer>Made for friends, wherever they are. 🎄</footer></body></html>;
}