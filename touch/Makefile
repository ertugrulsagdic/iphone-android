MXML_DIR ?= mxml-3.1
LDFLAGS = -L$(MXML_DIR) -Lmtfw
LIBRARIES = -lmxml -lmtfw -lpthread
CFLAGS = -O2 -Wall -I$(MXML_DIR) -I`pwd`/mtfw

hx-touchd: hx-touchd.o mtfw/libmtfw.a $(MXML_DIR)/libmxml.a
	$(CC) -o $@ $(LDFLAGS) $^ $(LIBRARIES)

mtfw/libmtfw.a:
	make -C mtfw CFLAGS="$(CFLAGS)" CC=$(CC) AR=$(AR)

$(MXML_DIR)/libmxml.a:
	make -C $(MXML_DIR) CFLAGS="$(CFLAGS)" CC=$(CC) AR=$(AR)

clean:
	make -C mtfw clean
	make -C $(MXML_DIR) clean
	rm -f hx-touchd.o hx-touchd
