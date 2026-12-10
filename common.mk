# Note: Make sure to use compatible arcilator and LLVM builds
ARCILATOR_UTILS_ROOT ?= $(dir $(shell which arcilator))
LLVM_UTILS_ROOT      ?= $(dir $(shell which llc))

ifeq ($(ARCILATOR_UTILS_ROOT),)
  $(error Could not find arcilator executable)
endif

ifeq ($(LLVM_UTILS_ROOT),)
  $(error Could not find llc executable)
endif

VERILATOR_ROOT ?= $(shell verilator -getenv VERILATOR_ROOT)

ARCRUNTIME_INCLUDE_DIR   ?= $(ARCILATOR_UTILS_ROOT)/../../include
ARCRUNTIME_CIRCT_LIB_DIR ?= $(ARCILATOR_UTILS_ROOT)/../lib
ARCRUNTIME_LLVM_LIB_DIR  ?= $(LLVM_UTILS_ROOT)/../lib

ARCRUNTIME_LIB_NAME		 := CIRCTArcRuntime
ARCRUNTIME_LIB_FILE		 := $(wildcard $(ARCRUNTIME_CIRCT_LIB_DIR)/lib$(ARCRUNTIME_LIB_NAME).a $(ARCRUNTIME_CIRCT_LIB_DIR)/lib$(ARCRUNTIME_LIB_NAME).so)

ifeq ($(ARCRUNTIME_LIB_FILE),)
  $(error Could not find lib$(ARCRUNTIME_LIB_NAME).so or lib$(ARCRUNTIME_LIB_NAME).a in $(ARCRUNTIME_CIRCT_LIB_DIR))
endif

ARCRUNTIME_CXXFLAGS += -I$(ARCRUNTIME_INCLUDE_DIR)
ARCRUNTIME_LD_FLAGS  = -L$(ARCRUNTIME_CIRCT_LIB_DIR)
ARCRUNTIME_LD_FLAGS += -L$(ARCRUNTIME_LLVM_LIB_DIR)
ARCRUNTIME_LD_FLAGS += -lLLVMSupport -lLLVMDemangle

# If the runtime library has been build with FST trace support we also need
# libfst and libz.
NM_OPTS := $(if $(filter %.so,$(ARCRUNTIME_LIB_FILE)),-D)
ifneq ($(shell nm $(NM_OPTS) --undefined-only $(ARCRUNTIME_LIB_FILE) 2>/dev/null | grep fstWriter),)
  ARCRUNTIME_LD_FLAGS += -lfst -lz
endif
