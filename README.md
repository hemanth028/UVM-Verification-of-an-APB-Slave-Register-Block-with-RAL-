# APB Slave Register Block: UVM Verification with RAL
    
A learning project. A UVM testbench, including a Register Abstraction Layer (RAL) model, that verifies a small register-based APB slave.



<img width="1600" height="645" alt="image" src="https://github.com/user-attachments/assets/e4fa0672-9d3c-4364-910f-52251793af95" />

## What the project is

- **DUT:** an APB slave with 7 registers of different access types: RW, RO, W1C and RC.
- **Testbench:** an APB master agent, a scoreboard, functional coverage and protocol assertions.
- **RAL model:** the 7 registers described in UVM RAL, used for register read/write, reset-value checking and mirror checking.

### Register map

| Offset | Register | Access |
|---|---|---|
| 0x00 | CTRL | RW |
| 0x04 | STATUS | RO (set by hardware) |
| 0x08 | DATA | RW |
| 0x0C | ID | RO |
| 0x10 | INT_STATUS | W1C |
| 0x14 | INT_EN | RW |
| 0x18 | ERR_ADDR | RC (cleared on read) |

## Special features

- **Four register access types** (RW, RO, W1C, RC) modeled in RAL, with hardware-driven fields marked volatile.
- **Explicit prediction:** the RAL mirror is updated by a monitor-fed predictor, so it also follows accesses that do not go through RAL.
- **Wait-state support:** the slave can insert wait states, and the driver handles `PREADY` with a timeout.
- **Error handling in the DUT:** an unmapped or unaligned address returns `PSLVERR`, and the address is latched in `ERR_ADDR`.
- **Small operation engine and interrupt:** writing DATA while enabled starts an operation that sets `done` and an interrupt bit.
- **3 SVA protocol assertions** and an interface with clocking blocks.
- **Functional coverage** on register address, read/write, error and CTRL mode, with crosses.

## Tests run

All runs used a fixed seed (`954395`) and finished with 0 `UVM_ERROR` and 0 `UVM_FATAL`.

| Test | What it does | Result | Functional coverage |
|---|---|---|---|
| `apb_all` | directed sequences (no RAL) | PASSED, 119 checks | 93.45% |
| `apb_ral_smoke` | front-door write/read through RAL | PASSED, 8 checks | 41.67% |
| `apb_ral_hw_reset` | built-in `uvm_reg_hw_reset_seq` on all registers | PASSED, 14 checks | 45.83% |
| `apb_ral_basic` | `set`/`update`/`mirror`, W1C, RC and RO behavior | PASSED, 27 checks | 76.19% |

Coverage is per single test, not merged.
