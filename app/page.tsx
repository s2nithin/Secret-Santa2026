import {createClient} from "@/lib/supabase/server";
import CreateEvent from "@/components/CreateEvent";
import JoinEvent from "@/components/JoinEvent";
import Link from "next/link";
export default async function Home(){
 const supabase=await createClient(); const {data:{user}}=await supabase.auth.getUser();
 let events:any[]=[];
 if(user){const {data}=await supabase.from("events").select("id,name,budget,currency,status,invite_code,draw_at").eq("created_by",user.id).order("created_at",{ascending:false});events=data||[];}
 return <main><section className="hero"><div className="eyebrow">🎄 The gift of giving</div><h1>Secret Santa, anywhere.</h1><p>Create a group, invite your friends and let the festive mystery begin.</p></section>
 {!user?<div className="panel"><h2>Start your Secret Santa</h2><p className="muted">Sign in with your email to create an event or join a friend's exchange.</p><Link className="btn" href="/login">Continue with email →</Link></div>:<><div className="actions"><Link className="btn light" href="/dashboard">My secret assignment →</Link></div><CreateEvent email={user.email||""}/><section className="panel"><h2>Your hosted events</h2>{events.length===0?<p className="muted">You haven't created an event yet.</p>:events.map(e=><div className="event" key={e.id}><h3>{e.name}</h3><span className="pill">{e.status}</span><p className="muted">Budget: {e.currency} {e.budget} · Invite code: {e.invite_code}</p><Link className="btn light" href={`/event/${e.id}`}>Manage event →</Link></div>)}</section></>}
 <JoinEvent/>
 </main>
}