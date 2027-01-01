"""Challenge individual gates using disposable copies of the actual transcripts."""
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
from review import SAW, anchors, census, order, records, transcript

source=Path(sys.argv[1])
passed=0


def challenge(name, check, reason, prefix=None, change=None):
    global passed
    with TemporaryDirectory() as scratch:
        root=Path(scratch)
        target=root/(name+".log")
        rows=(source/target.name).read_text().splitlines(keepends=True)
        target.write_text("".join(rows))
        check(root)
        if prefix is None:
            target.unlink()
        else:
            index,=[i for i,row in enumerate(rows) if row.startswith(prefix)]
            new=change(rows[index])
            assert new!=rows[index]
            rows[index]=new
            target.write_text("".join(rows))
        try:
            check(root)
        except AssertionError as error:
            assert str(error)==reason,(reason,error)
            print("REJECT",reason)
            passed+=1
        else:
            raise AssertionError("accepted "+reason)


def quiet(reason,prefix,change):
    challenge("after-silence",lambda root:census(root,"after","silence"),reason,prefix,change)


quiet("hunger 219","ROW [219,",lambda s:s.replace("No recorded cause.","Hungry, with no meal offered. No recorded cause."))
quiet("hunger 46","ROW [46,",lambda s:s.replace("No meal was offered.","Hungry. No meal was offered."))
quiet("allocation","ROW [219,",lambda s:s.replace("No recorded cause.","A neighbor had priority."))
challenge("anchors",anchors,"table outcome","MEAL ",lambda s:s.replace("Holly used it at 20 s.",""))
name="after-640x360-normal"
def card(root):
    order(transcript(root/(name+".log")))
challenge(name,card,"missing observation","CARD juniper ",lambda s:s.replace(SAW,""))
challenge("records-24-read",lambda root:records(root,24,"read"),"memory leak foreign",
          "ISOLATED foreign ",lambda s:s.replace("Water was available",SAW+" Water was available"))
challenge(name,card,"order dependence","CARD back ",lambda s:s.replace("Northwest household","Another household"))
quiet("missing row","ROW [46,",lambda s:"")
quiet("duplicate decision","ROW [219,",lambda s:s.replace("[219,","[46,"))
challenge("after-rain",lambda root:census(root,"after","rain"),"missing after-rain.log")
quiet("missing or duplicate terminal","CENSUS_OK ",lambda s:"")
challenge("anchors",anchors,"diner identity","MEAL ",lambda s:s.replace('"title":"Holly"','"title":"Briar"'))
challenge("anchors",anchors,"setter return link","MEAL ",lambda s:s.replace('"follow":["why",6,46],',''))
challenge(name,card,"fetch history link","CARD fetch ",lambda s:s.replace('"older":["why",15,119]',''))
challenge("after-rain",lambda root:census(root,"after","rain"),"incorrect terminal after-rain.log",
          "CENSUS_OK ",lambda s:s.replace("5510","55100"))
challenge(name,card,"incorrect terminal after-640x360-normal.log","CARDS_OK ",lambda s:s.replace("9497","0"))
assert passed==16
print(f"CHALLENGES_OK accepted={passed} refused={passed}")
