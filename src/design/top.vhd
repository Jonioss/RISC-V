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
    signal pc, next_pc, pc_add4, pc_addimm, instr, imm, rd1, rd2, alu_b, alu_res, mem_rd, wb_data, alu_a: std_logic_vector(31 downto 0);
    signal branch, zero, RegWrite, ALUSrc, MemRead, MemWrite, B, J, J_reg, ALUSrcA: std_logic;
    signal ResultSrc, ALUOp: std_logic_vector(1 downto 0);
    signal alu_ctrl: std_logic_vector(3 downto 0);

begin

    -- THE UNITS --
    PCU: entity work.dff generic map(32) port map(clk=>clk, rst=>rst, q=>next_pc, d=>pc);
    PCU_ADD4: entity work.adder port map(pc=>pc, imm=>imm, ctrl_add=>'1', pc_next=>pc_add4, ovf=>open);
    PCU_IMM: entity work.adder port map(pc=>pc, imm=>imm, ctrl_add=>'0', pc_next=>pc_addimm, ovf=>open);
    REGU: entity work.reg_file port map(addr_read1=>instr(19 downto 15), addr_read2=>instr(24 downto 20), addr_wr=>instr(11 downto 7), clk=>clk, wr_en=>RegWrite, wr_data=>wb_data, data_rd1=>rd1, data_rd2=>rd2);
    IMMU: entity work.imm_gen port map(op=>instr, imm=>imm);
    IMEMU: entity work.imem generic map(FILENAME) port map(pc=>pc, instr=>instr);
    CTRLU: entity work.control_unit port map(opcode=>instr(6 downto 0), RegWrite=>RegWrite, ALUSrc=>ALUSrc, MemRead=>MemRead, MemWrite=>MemWrite, B=>B, J=>J, J_reg=>J_reg, ResultSrc=>ResultSrc, ALUOp=>ALUOp, ALUSrcA=>ALUSrcA);
    ALUCTRLU: entity work.alu_control port map(ALUOp=>ALUOp, funct3=>instr(14 downto 12), funct7_5=>instr(30), op5=>instr(5), alu_ctrl=>alu_ctrl);
    
    alu_b <= rd2 when ALUSrc = '0' else imm;
    
    ALUU: entity work.alu port map(a=>alu_a, b=>alu_b, ALUOp=>alu_ctrl, res=>alu_res, ovf=>ovf, zero=>zero);
    DMEMU: entity work.data_mem port map(clk=>clk, MemWrite=>MemWrite, MemRead=>MemRead, addr=>alu_res, data_wr=>rd2, data_rd=>mem_rd, funct3=>instr(14 downto 12));

    -- AUIPC ALU INPUT A MUX --
    alu_a <= rd1 when ALUSrcA='0' else pc;

    -- WRITE-BACK MUX --
    with ResultSrc select wb_data <= alu_res when "00",
        mem_rd when "01",
        pc_add4 when "10",
        imm when others;
    
    -- BRANCH LOGIC --
    branch <= B and (zero xor instr(12) xor instr(14));

    -- NEXT PC LOGIC --
    next_pc <= alu_res(31 downto 1) & '0' when J_reg = '1' else 
        pc_addimm when J = '1' or branch = '1' else
        pc_add4;

    -- UPDATE PC, SHOW OUTPUTS --
    pc_out <= pc;
    instr_out <= instr;
    alu_out <= alu_res;

end architecture rtl;

