from __future__ import annotations
import argparse, re, struct, subprocess, tempfile
from pathlib import Path
from bridge_harness import BridgeServer, configure_stock, run_until_break, as_int, field_int


def require(v,msg):
    if not v: raise AssertionError(msg)

def labels_from(path: Path):
    return {name.lower():int(addr,16) for addr,name in re.findall(r'^00\s+([0-9A-Fa-f]{4})\s+(\S+)\s*$',path.read_text(errors='replace'),re.M)}

def assemble(mads: Path, source: Path, build: Path):
    xex=build/(source.stem+'.xex'); lab=build/(source.stem+'.lab')
    r=subprocess.run([str(mads),str(source),f'-o:{xex}',f'-t:{lab}'],capture_output=True,text=True,timeout=60)
    require(r.returncode==0,r.stdout+r.stderr); return xex,labels_from(lab)

def boot_to(a,xex,labels,label,frames=360):
    bp=a.bp_set(labels[label])
    try:
        a.boot(str(xex.resolve())); a.frame(frames); a.clock()
        regs=a.regs(); require(as_int(regs['PC'])==labels[label],f'{label}: PC={regs["PC"]}')
        return regs
    finally:
        a.bp_clear(bp)

def hit(a,labels,label,frames=360):
    return run_until_break(a,labels[label],frames)

def test_bitmap(a,xex,l):
    a.boot(str(xex.resolve())); a.frame(120); a.regs()
    stacks=[]
    for _ in range(3):
        r=hit(a,l,'my_vbi',3); stacks.append(as_int(r['S'])); a.frame(1); a.regs()
    require(len(set(stacks))==1,f'VBI stack drift {stacks}')
    require(a.peek(l['frame_count'],1)[0]>=3,'frame_count did not advance')
    require(field_int(a.antic(),'NMIEN')==0xC0,'interrupts disabled')
    hit(a,l,'my_dli',3); require(field_int(a.gtia(),'COLPF0')==0x28,'upper color wrong')
    hit(a,l,'main',3); require(field_int(a.gtia(),'COLPF0')==0x48,'DLI color write missing')
    saved_dl=a.peek16(l['saved_dl']); saved_vbi=a.peek16(l['saved_vbi']); saved_dli=a.peek16(l['saved_dli'])
    a.consol(start=True); hit(a,l,'cleanup_return',30); a.consol()
    require(a.peek16(0x230)==saved_dl,'display pointer not restored')
    require(a.peek16(0x224)==saved_vbi,'VBI vector not restored')
    require(a.peek16(0x200)==saved_dli,'DLI vector not restored')
    require(field_int(a.antic(),'NMIEN')==0x40,'NMI mask not restored')

def test_pmg(a,xex,l):
    boot_to(a,xex,l,'frame')
    a.frame(2); a.regs()
    an=a.antic(); gt=a.gtia()
    require(field_int(an,'DMACTL')==0x3A,'player DMA off'); require(field_int(an,'PMBASE')==0x40,'wrong PMG base')
    require(field_int(gt,'HPOSP0')==100,'player position wrong'); require(field_int(gt,'GRACTL')==2,'player output off')
    a.consol(start=True); hit(a,l,'cleanup_return',30); a.consol()
    require(a.peek(0x22F,1)[0]==a.peek(l['saved_dma'],1)[0],'DMA shadow leaked')
    require(a.peek(0x2C0,1)[0]==a.peek(l['saved_color'],1)[0],'player color leaked')
    gt=a.gtia(); require(field_int(gt,'GRACTL')==0,'player output left on'); require(field_int(gt,'HPOSP0')==0,'player position left active')

def test_joystick(a,xex,l):
    boot_to(a,xex,l,'check_exit'); screen=a.peek16(0x58); require(a.peek(screen,2)==b'\x26\x11','neutral joystick display wrong')
    a.consol(start=True); hit(a,l,'done',30); a.consol()

def test_pokey(a,xex,l,standard):
    boot_to(a,xex,l,'next_frame'); pk=a.pokey(); require(field_int(pk,'AUDF1')==72,'tone frequency wrong'); require(field_int(pk,'AUDC1')==0xA8,'tone output off')
    clock=a.peek(0x14,1)[0]; hit(a,l,'done',120); ticks=(a.peek(0x14,1)[0]-clock)&255
    require(ticks==(50 if standard=='pal' else 60),f'tone duration {ticks}')
    require(field_int(a.pokey(),'AUDC1')==0,'tone left on')

def test_disk_no_drive(a,xex,l):
    boot_to(a,xex,l,'done',600); require(a.peek(l['example_status'],1)[0]==0x8A,'expected no-device timeout')

def make_atr(path: Path):
    sector=bytearray(128); sector[:8]=b'\x00\x01\x00\x07\x00\x07\x38\x60'; sector[16:32]=b'ATARI TEST DATA!'
    path.write_bytes(struct.pack('<HHH',0x296,720*128//16,128)+bytes(10)+sector+bytes(719*128)); return bytes(sector)

def test_disk_image(a,xex,l,build):
    atr=build/'read-only-fixture.atr'; sector=make_atr(atr); a.mount(0,str(atr.resolve()),mode='ro')
    boot_to(a,xex,l,'done',600); require(a.peek(l['example_status'],1)[0]==1,'ATR read failed'); require(a.memdump(l['sector_buffer'],128)==sector,'ATR sector data wrong')

def test_text_io(a,xex,l):
    boot_to(a,xex,l,'read_key'); a.key('A'); hit(a,l,'done',120)
    require(a.peek(l['example_status'],1)[0]==1,'CIO failed'); require(a.peek(l['key_buffer'],1)[0]==ord('A'),'key translation failed')
    channel=a.peek(l['channel'],1)[0]; require(a.peek(0x340+channel,1)[0]==0xFF,'K: channel leaked')

def test_os_off(a,xex,l):
    boot_to(a,xex,l,'done',600); require(field_int(a.pia(),'PORTB')==a.peek(l['saved_portb'],1)[0],'OS mapping not restored')
    require(a.peek(l['masked_ticks'],1)[0]==0,'deferred VBI ran with I set'); require(a.peek(l['deferred_ticks'],1)[0]>=3,'deferred VBI did not run')
    require(a.peek16(0x224)==a.peek16(l['saved_vbi']),'OS-off VBI leaked'); require(field_int(a.antic(),'NMIEN')==0x40,'NMI mask not restored')

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--bridge-exe',type=Path,required=True); ap.add_argument('--skills-root',type=Path,required=True); ap.add_argument('--mads',type=Path,required=True); ap.add_argument('--rom',type=Path)
    o=ap.parse_args(); examples=o.skills_root/'examples'
    names=['bitmap-dli-vbi','pmg','pokey-tone','joystick','disk-read','text-io','os-off-vbi']
    with tempfile.TemporaryDirectory(prefix='altirra-bridge-skills-smoke-') as td:
        build=Path(td); programs={n:assemble(o.mads,examples/f'{n}.asm',build) for n in names}
        for standard in ('pal','ntsc'):
            with BridgeServer(o.bridge_exe) as a:
                def reset(): configure_stock(a,standard,o.rom); a.config('siopatch','off')
                reset(); test_bitmap(a,*programs['bitmap-dli-vbi']); print('PASS',standard.upper(),'bitmap-dli-vbi',flush=True)
                reset(); test_pmg(a,*programs['pmg']); print('PASS',standard.upper(),'pmg',flush=True)
                reset(); test_pokey(a,*programs['pokey-tone'],standard); print('PASS',standard.upper(),'pokey-tone',flush=True)
                reset(); test_joystick(a,*programs['joystick']); print('PASS',standard.upper(),'joystick',flush=True)
                reset(); test_disk_no_drive(a,*programs['disk-read']); print('PASS',standard.upper(),'disk-read',flush=True)
                reset(); test_disk_image(a,*programs['disk-read'],build); print('PASS',standard.upper(),'disk-read-image',flush=True)
                reset(); test_text_io(a,*programs['text-io']); print('PASS',standard.upper(),'text-io',flush=True)
                reset(); test_os_off(a,*programs['os-off-vbi']); print('PASS',standard.upper(),'os-off-vbi',flush=True)
    print('PASS: 16 AltirraBridge full-machine cases')

if __name__=='__main__': main()
