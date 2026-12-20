"use client";
import {useState} from "react";import {createClient} from "@/lib/supabase/client";
export default function CreateEvent({email}:{email:string}){
 const [name,setName]=useState("Christmas Secret Santa 2026"),[budget,setBudget]=useState("500"),[date,setDate]=useState(""),[busy,setBusy]=useState(false),[msg,setMsg]=useState("");
 async function submit(e:React.FormEvent){e.preventDefault();setBusy(true);setMsg("");const s=createClient();const {data:{user}}=await s.auth.getUser();if(!user){setMsg("Please sign in again.");setBusy(false);return}
 const {data,error}=await s.from("events").insert({name,budget:Number(budget),currency:"INR",created_by:user.id,draw_at:date||null}).select("id").single();
 if(error)setMsg(error.message);else window.location.href=`/event/${data.id}`;setBusy(false);
 }
 return <form className="panel" onSubmit={submit}><h2>✨ Create an event</h2><div className="grid"><div className="field"><label>Event name</label><input required value={name} onChange={e=>setName(e.target.value)} maxLength={80}/></div><div className="field"><label>Gift budget (₹ per person)</label><input required type="number" min="1" max="100000" value={budget} onChange={e=>setBudget(e.target.value)}/></div></div><div className="field"><label>Draw / reveal date (optional)</label><input type="date" value={date} onChange={e=>setDate(e.target.value)}/></div><p className="muted">Signed in as {email}. You can invite friends after creating the event.</p><button className="btn" disabled={busy}>{busy?"Creating…":"Create Secret Santa event →"}</button>{msg&&<div className="notice error">{msg}</div>}</form>
}