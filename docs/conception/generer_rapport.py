"""Génère le dossier de conception EMSIDrive et ses figures."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

ROOT = Path(__file__).resolve().parents[2]
OUT = Path(__file__).resolve().parent
FIG = OUT / 'figures'
CAP = OUT / 'captures'
FIG.mkdir(exist_ok=True)
CAP.mkdir(exist_ok=True)
INK = '#183449'
TEAL = '#087E83'
BLUE = '#E6F3F3'
GRAY = '#526879'
FONT = Path('C:/Windows/Fonts/arial.ttf')
FONT_B = Path('C:/Windows/Fonts/arialbd.ttf')
def font(n, bold=False):
    return ImageFont.truetype(str(FONT_B if bold else FONT), n)
def canvas(w=1600, h=900):
    im = Image.new('RGB', (w,h), 'white')
    return im, ImageDraw.Draw(im)
def box(d, xy, title, sub='', fill=BLUE):
    d.rounded_rectangle(xy, radius=18, fill=fill, outline=TEAL, width=3)
    x,y,X,Y=xy
    lines = title.split('\n') + (sub.split('\n') if sub else [])
    heights = [34 if i < len(title.split('\n')) else 28 for i in range(len(lines))]
    yy = (y+Y-sum(heights))/2
    for i,(s,hh) in enumerate(zip(lines,heights)):
        f=font(30 if i < len(title.split('\n')) else 24, i < len(title.split('\n')))
        size=f.size
        while d.textlength(s,font=f) > (X-x)*.90 and size>16:
            size-=1; f=font(size,i < len(title.split('\n')))
        d.text(((x+X)/2, yy+hh/2),s,font=f,fill=INK,anchor='mm')
        yy+=hh
def line(d, pts, label=None, at=None):
    d.line(pts, fill=GRAY, width=4, joint='curve')
    if label and at:
        b=d.textbbox(at,label,font=font(22),anchor='mm')
        d.rectangle((b[0]-6,b[1]-3,b[2]+6,b[3]+3),fill='white')
        d.text(at,label,font=font(22),fill=INK,anchor='mm')
def save(im,name):
    im.save(FIG / (name+'.png'))

def figures():
    im,d=canvas(h=760)
    box(d,(30,255,310,405),'Étudiant','Conducteur / passager')
    box(d,(1290,255,1570,405),'Administrateur')
    cases=[('Compte et profil',380,35),('Publier / rechercher',380,175),('Réserver / suivre',380,315),('Planning et suggestions',820,35),('Messages et avis',820,175),('Signaler un problème',820,315),('Superviser les trajets',820,470),('Examiner les signalements',820,600)]
    for name,x,y in cases:
        box(d,(x,y,x+385,y+95),name)
    for y in (82,222,362): line(d,[(310,330),(345,330),(345,y),(380,y)])
    for y in (82,222,362): line(d,[(310,330),(330,330),(330,435),(790,435),(790,y),(820,y)])
    for y in (517,647): line(d,[(1290,330),(1240,330),(1240,y),(1205,y)])
    save(im,'01_cas_utilisation')
    im,d=canvas(h=620)
    box(d,(40,70,410,230),'Application Flutter','Étudiants')
    box(d,(40,370,410,530),'Angular','Administration')
    box(d,(590,215,1010,385),'API Spring Boot','Services métier')
    box(d,(1190,65,1560,225),'PostgreSQL','Données persistantes')
    box(d,(1190,370,1560,530),'Services externes','Cartographie, push, OCR')
    line(d,[(410,150),(500,150),(500,260),(590,260)],'HTTP',(500,205))
    line(d,[(410,450),(500,450),(500,345),(590,345)],'HTTP',(500,398))
    line(d,[(1010,260),(1095,260),(1095,145),(1190,145)],'SQL',(1095,190))
    line(d,[(1010,345),(1095,345),(1095,450),(1190,450)])
    save(im,'02_architecture')
    im,d=canvas(h=820)
    # Vue conceptuelle partielle, cardinalités sur les liens.
    nodes=[((600,20,1000,130),'Utilisateur','users'),((35,225,420,335),'Véhicule','vehicles'),((600,225,1000,335),'Offre','ride_offers'),((1180,225,1565,335),'Demande','ride_requests'),((600,450,1000,560),'Réservation','bookings'),((35,680,420,790),'Message','ride_messages'),((600,680,1000,790),'Évaluation','ratings'),((1180,450,1565,560),'Partage des frais','fuel_splits'),((1180,680,1565,790),'Contribution','fuel_shares')]
    for xy,t,s in nodes: box(d,xy,t,s)
    line(d,[(700,130),(700,175),(225,175),(225,225)],'1 → N',(400,175))
    line(d,[(800,130),(800,225)],'1 → N',(800,180))
    line(d,[(900,130),(900,175),(1370,175),(1370,225)],'1 → N',(1150,175))
    line(d,[(800,335),(800,450)],'1 → N',(800,393))
    line(d,[(1180,300),(1050,300),(1050,490),(1000,490)],'0..1',(1050,365))
    line(d,[(600,505),(500,505),(500,735),(420,735)],'1 → N',(500,610))
    line(d,[(800,560),(800,680)],'1 → N',(800,620))
    line(d,[(1000,280),(1130,280),(1130,505),(1180,505)],'0..1',(1130,420))
    line(d,[(1370,560),(1370,680)],'1 → N',(1370,620))
    save(im,'03_modele_donnees')
    im,d=canvas(h=390)
    for xy,t,s in [((25,110,385,255),'Utilisateur','users'),((430,110,790,255),'Planning','schedules'),((835,110,1195,255),'Créneau','schedule_slots'),((1240,110,1580,255),'Import','schedule_import_jobs')]: box(d,xy,t,s)
    line(d,[(385,180),(430,180)],'1:N',(405,80))
    line(d,[(790,180),(835,180)],'1:N',(812,80))
    line(d,[(205,255),(205,335),(1410,335),(1410,255)],'1 → N',(800,335))
    save(im,'05_donnees_planning')
    im,d=canvas(h=720)
    steps=[('1','Publier une annonce','Étudiant'),('2','Consulter et accepter','Partenaire'),('3','Confirmer la réservation','API'),('4','Partager la position','Conducteur'),('5','Terminer et établir le bilan','Conducteur'),('6','Évaluer et répartir les frais','Participants')]
    for i,(n,t,s) in enumerate(steps):
        x=35+(i%3)*525; y=45+(i//3)*345
        box(d,(x,y,x+460,y+180),n+'  '+t,s)
    for y in (135,480):
        line(d,[(495,y),(560,y)])
        line(d,[(1020,y),(1085,y)])
    line(d,[(1315,225),(1315,285),(265,285),(265,390)])
    save(im,'04_cycle_trajet')

def shade(cell, color):
    p=cell._tc.get_or_add_tcPr(); s=OxmlElement('w:shd'); s.set(qn('w:fill'),color); p.append(s)
def table(doc,headers,rows):
    t=doc.add_table(rows=1,cols=len(headers)); t.style='Table Grid'; t.autofit=False
    widths=(3.65,3.05) if headers[0]=='Méthode et chemin' else (2.05,4.65)
    for col,w in zip(t.columns,widths): col.width=Inches(w)
    borders=OxmlElement('w:tblBorders')
    for edge in ('top','left','bottom','right','insideH','insideV'):
        e=OxmlElement('w:'+edge); e.set(qn('w:val'),'single'); e.set(qn('w:sz'),'5'); e.set(qn('w:color'),'D9E2E3'); borders.append(e)
    t._tbl.tblPr.append(borders)
    for c,v in zip(t.rows[0].cells,headers):
        c.text=v; shade(c,'176C73')
        for r in c.paragraphs[0].runs: r.font.color.rgb=RGBColor(255,255,255); r.bold=True
    t.rows[0]._tr.get_or_add_trPr().append(OxmlElement('w:tblHeader'))
    for i,row in enumerate(rows):
        cells=t.add_row().cells
        for c,v in zip(cells,row):
            c.text=v
            if i%2==0: shade(c,'F0F6F6')
            for r in c.paragraphs[0].runs:
                r.font.color.rgb=RGBColor.from_string('183449'); r.font.size=Pt(11)
    for row in t.rows:
        for c,w in zip(row.cells,widths):
            c.width=Inches(w)
            for q in c.paragraphs:
                q.paragraph_format.space_after=Pt(3); q.paragraph_format.space_before=Pt(3)
    return t
def p(d,s): d.add_paragraph(s)
def h(d,s): d.add_heading(s,level=2)
def page(d,s): d.add_page_break(); d.add_heading(s,level=1)
def fig(d,name,caption,width=6.2):
    q=d.add_paragraph(); q.alignment=WD_ALIGN_PARAGRAPH.CENTER
    q.paragraph_format.keep_with_next=True
    q.add_run().add_picture(str(FIG/(name+'.png')),width=Inches(width))
    q=d.add_paragraph(caption,'Caption'); q.alignment=WD_ALIGN_PARAGRAPH.CENTER
def picture(d,path,caption,width=2.15):
    d.add_picture(str(path),width=Inches(width)); d.add_paragraph(caption,'Caption')

if __name__ == '__main__':
    from rapport_detaille import construire
    construire()
