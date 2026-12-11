# Filename: Makefile

# Version  Developer        Date     Change
# -------  ---------------  -------  -----------------------
# 1.0      John Good        03Jan11  Original SunOS Makefile

DATA_DIR = $(shell cd ../../data; pwd)

CPPFLAGS +=	-I. -I.. -I../../lib/include -I../../lib/freetype/include \
		-I../../lib/freetype/include/freetype2 -I../../Montage \
                -D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64 \
                -DFONT_DIR='"$(DATA_DIR)/fonts/"' $(CFITSIO_CFLAGS)
CFLAGS   +=	-std=c99 -fPIC
CFITSIO_LIBS ?= -lcfitsio
# Link the bundled freetype statically: lib/freetype/lib also holds its shared
# library, which -lfreetype would pick and the loader can't find at run time.
LIBS      =     -L../../lib -lwcs -lcoord $(CFITSIO_LIBS) -ljpeg -llodepng -lmtbl -ljson -lcmd \
                ../../lib/freetype/lib/libfreetype.a -lm

mViewer: mViewer.o montageViewer.o mViewer_graphics.o mViewer_grid.o mViewer_boundingbox.o \
  ../util/checkHdr.o ../util/checkWCS.o
	$(CC) $(LDFLAGS) -o $@ $^ $(LIBS)

install:
		cp mViewer ../../bin

clean:
		rm -f mViewer *.o
