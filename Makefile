ifeq ($(strip $(DEVKITPRO)),)
$(error DEVKITPRO is not set)
endif
include $(DEVKITPRO)/libnx/switch_rules

TARGET  := McEngine
BUILD   := build
SOURCES := $(shell find src -name '*.cpp')
OBJECTS := $(SOURCES:%.cpp=$(BUILD)/%.o)
INCDIRS := $(shell find src -type d) include
PKG     := $(DEVKITPRO)/portlibs/switch/bin/aarch64-none-elf-pkg-config
PKGS    := sdl2 SDL2_mixer freetype2 libjpeg glesv2 egl

ARCH     := -march=armv8-a+crc+crypto -mtune=cortex-a57 -mtp=soft -fPIE
CXXFLAGS := -std=gnu++17 -O2 -w -fpermissive -ffunction-sections $(ARCH) -D__SWITCH__ \
            $(addprefix -I,$(INCDIRS)) -I$(LIBNX)/include -I$(PORTLIBS)/include \
            -I$(PORTLIBS)/include/freetype2/freetype $(shell $(PKG) --cflags $(PKGS))
LDFLAGS  := -specs=$(DEVKITPRO)/libnx/switch.specs $(ARCH)
# the bundled SDL_mixer_ext replaces the normal SDL2_mixer library
LIBS     := -Llib -L$(LIBNX)/lib -L$(PORTLIBS)/lib -lSDL2_mixer_ext \
            $(filter-out -lSDL2_mixer,$(shell $(PKG) --libs --static $(PKGS))) -ltimidity -lnx -lm

all: $(TARGET).nro

$(BUILD)/%.o: %.cpp
	@mkdir -p $(dir $@)
	@echo $<
	@$(CXX) $(CXXFLAGS) -c $< -o $@

$(TARGET).elf: $(OBJECTS)
	$(CXX) $(LDFLAGS) $^ $(LIBS) -o $@

$(TARGET).nro: $(TARGET).elf
	nacptool --create "McOsu" "McKay" "33.15-gyro" $(TARGET).nacp
	elf2nro $< $@ --icon=icon.jpg --nacp=$(TARGET).nacp --romfsdir=romfs

clean:
	rm -rf $(BUILD) $(TARGET).elf $(TARGET).nro $(TARGET).nacp
