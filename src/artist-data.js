export const artistClients=[
 {id:'julia',name:'Júlia Vieira',initials:'JV',project:'Projeto botânico no antebraço',price:450,cost:110},
 {id:'pedro',name:'Pedro Almeida',initials:'PA',project:'Blackwork geométrico no braço',price:800,cost:180},
 {id:'marina',name:'Marina Santos',initials:'MS',project:'Ramo de oliveira na costela',price:550,cost:125}
];
export const artistThreads={
 pedro:[{sender:'client',text:'Oi, Rafael! Gostaria de uma composição geométrica no braço.',time:'10:10'},{sender:'artist',text:'Olá, Pedro! Podemos trabalhar uma composição exclusiva em blackwork. Você tem referências?',time:'10:18'},{sender:'client',text:'Tenho sim! Quero algo com bastante contraste, com cerca de 16 cm.',time:'10:21'}],
 marina:[{sender:'client',text:'Oi! Gostaria de tatuar um ramo de oliveira na costela.',time:'09:30'},{sender:'artist',text:'Oi, Marina! Adorei a ideia. Podemos fazer uma composição delicada por R$ 550.',time:'09:42'},{sender:'client',text:'Perfeito. Consigo ir na sexta de manhã. Esse horário está disponível?',time:'09:45'}]
};
export const initialAppointments=[
 {id:'a1',client:'julia',date:'2026-10-22',start:'10:00',end:'12:00',status:'confirmed'},
 {id:'a2',client:'pedro',date:'2026-10-22',start:'14:00',end:'17:00',status:'confirmed'},
 {id:'a3',client:'marina',date:'2026-10-23',start:'10:00',end:'12:00',status:'confirmed'},
 {id:'a4',client:'pedro',date:'2026-10-24',start:'13:00',end:'16:00',status:'confirmed'}
];
export const completedSessions=[
 {date:'2026-09-05',client:'laura',revenue:600,cost:150},{date:'2026-09-12',client:'pedro',revenue:750,cost:200},{date:'2026-09-19',client:'marina',revenue:550,cost:125},
 {date:'2026-10-03',client:'laura',revenue:600,cost:140},{date:'2026-10-08',client:'pedro',revenue:800,cost:180},{date:'2026-10-10',client:'marina',revenue:550,cost:125},{date:'2026-10-15',client:'julia',revenue:450,cost:110},{date:'2026-10-17',client:'renata',revenue:900,cost:220},{date:'2026-10-20',client:'lucas',revenue:700,cost:165}
];
export function getMetrics(month){const sessions=completedSessions.filter(s=>s.date.startsWith(month));const revenue=sessions.reduce((sum,s)=>sum+s.revenue,0),cost=sessions.reduce((sum,s)=>sum+s.cost,0);return {revenue,cost,profit:revenue-cost,margin:revenue?(revenue-cost)/revenue*100:0,clients:new Set(sessions.map(s=>s.client)).size,sessions:sessions.length,ticket:sessions.length?revenue/sessions.length:0}}
export function overlaps(appointments,candidate){return appointments.some(a=>a.status!=='cancelled'&&a.date===candidate.date&&a.start<candidate.end&&a.end>candidate.start)}
