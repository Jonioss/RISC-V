library ieee;
use ieee.std_logic_1164.all;

entity top is
    -- TOP FUNCTION --
    generic(FILENAME: string := "programs/alu_test.hex"); -- PROGRAM TO TEST
    port(clk, rst: in std_logic; -- CLOCK, RESET SIGNALS
    pc_out, instr_out, alu_out: out std_logic_vector(31 downto 0); -- DEBUG OUTPUTS
    ovf: out std_logic); -- DEBUG OUTPUT OVERFLOW
end entity top;

architecture rtl of top is

    -- INTERMEDIATE SIGNALS --
    signal addimm, alu_A, alu_B, next_pc: std_logic_vector(31 downto 0);
    signal zero: std_logic;

    -- IF/ID SIGNALS --
    signal add4, add4_1, pc, pc_1, instr, instd_1: std_logic_vector(31 downto 0);
    
    -- ID/EX SIGNALS --
    signal alu_ctrl, alu_ctrl_2: std_logic_vector(3 downto 0);
    signal funct3, funct3_2: std_logic_vector(2 downto 0);
    signal rd1, rd2, imm, add4_2, pc_2, rd1_2, rd2_2, imm_2: std_logic_vector(31 downto 0);
    signal wr_addr, wr_addr_2: std_logic_vector(4 downto 0);
    signal RegWrite_1, ALUSrc_1, MemRead_1, MemWrite_1, B_1, J_1, J_reg_1, ALUSrc_1: std_logic;
    signal ResultSrc_1: std_logic_vector(1 downto 0);

    -- EX/MEM SIGNALS --
    signal taken, MemRead_3, MemWrite_3, RegWrite_3, ResultSrc_3, taken_3: std_logic;
    signal target, res, add4_3, target_3, res_3, rd2_3, imm_3: std_logic_vector(31 downto 0);
    signal funct3_3: std_logic_vector(1 downto 0);
    signal wr_addr_3: std_logic_vector(4 downto 0);

    -- MEM/WB SIGNALS --
    signal MEM_data, add4_4, MEM_data_4, res_4, imm_4: std_logic_vector(31 downto 0);
    signal RegWrite_4, ResultSrc_4: std_logic;
    signal wr_addr_4: std_logic_vector(4 downto 0);

    -- CONTROL UNIT SIGNALS --
    signal RegWrite, ALUSrc, MemRead, MemWrite, B, J, J_reg, ALUSrcA: std_logic;
    signal ResultSrc, ALUOp: std_logic_vector(1 downto 0);

begin

    

end architecture rtl;

