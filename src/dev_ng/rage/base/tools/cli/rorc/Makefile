BUILD=rscbeta

RORC=win32_$(BUILD)\rorc_win32_$(BUILD).exe

DESTDIR=t:\rage\assets\sample_rmcore\drawable
DESTDIR2=t:\rage\assets\sample_creature\imtest_north
ARGS=-shaderpath t:\rage\assets

all: 	$(DESTDIR)/resourceTest.wdr \
	$(DESTDIR)/resourceTest.xdr \
	$(DESTDIR)/resourceTest.cdr \
	$(DESTDIR)/resourceTest.wtd \
	$(DESTDIR)/resourceTest.xtd \
	$(DESTDIR)/resourceTest.ctd \
	$(DESTDIR2)/entity.cdr \
	$(DESTDIR2)/entity.cbtm

$(DESTDIR)/resourceTest.wdr:
	$(RORC) entity.type resourceTest.wdr -path $(DESTDIR) $(ARGS)

$(DESTDIR)/resourceTest.xdr:
	$(RORC) entity.type resourceTest.xdr -path $(DESTDIR) $(ARGS)

$(DESTDIR)/resourceTest.cdr:
	$(RORC) entity.type resourceTest.cdr -path $(DESTDIR) $(ARGS)

$(DESTDIR)/resourceTest.wtd:
	$(RORC) entity.textures resourceTest.wtd -path $(DESTDIR) $(ARGS)

$(DESTDIR)/resourceTest.xtd:
	$(RORC) entity.textures resourceTest.xtd -path $(DESTDIR) $(ARGS)

$(DESTDIR)/resourceTest.ctd:
	$(RORC) entity.textures resourceTest.ctd -path $(DESTDIR) $(ARGS)

$(DESTDIR2)/entity.cdr:
	$(RORC) entity.type entity.cdr -path $(DESTDIR2) $(ARGS) -autotexdict -vertexopt

$(DESTDIR2)/entity.cbtm:
	$(RORC) entity.type entity.cbtm -path $(DESTDIR2) $(ARGS) -blendtargets -vertexopt
