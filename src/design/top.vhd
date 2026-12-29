library ieee;
use ieee.std_logic_1164.all;

entity top is
    -- TOP FUNCTION --
    generic(FILENAME: string := "v2_0_test.hex"); -- PROGRAM TO TEST
    port(clk, rst: in std_logic; -- CLOCK, RESET SIGNALS
    --pc_out, instr_out, alu_out: out std_logic_vector(31 downto 0); -- DEBUG OUTPUTS
    --ovf: out std_logic
    dbg: out std_logic);
end entity top;

architecture rtl of top is

    -- INTERMEDIATE SIGNALS --
    signal addimm, alu_A, alu_B, next_pc, wb_data: std_logic_vector(31 downto 0);
    signal zero: std_logic;

    -- IF/ID SIGNALS --
    signal add4, add4_1, pc, pc_1, instr, instr_1: std_logic_vector(31 downto 0);
    
    -- ID/EX SIGNALS --
    signal alu_ctrl, alu_ctrl_2: std_logic_vector(3 downto 0);
    signal funct3, funct3_2: std_logic_vector(2 downto 0);
    signal rd1, rd2, imm, add4_2, pc_2, rd1_2, rd2_2, imm_2: std_logic_vector(31 downto 0);
    signal wr_addr, wr_addr_2: std_logic_vector(4 downto 0);
    signal RegWrite_2, ALUSrc_2, MemRead_2, MemWrite_2, B_2, J_2, J_reg_2, ALUSrcA_2: std_logic;
    signal ResultSrc_2: std_logic_vector(1 downto 0);

    -- EX/MEM SIGNALS --
    signal taken, MemRead_3, MemWrite_3, RegWrite_3, taken_3: std_logic;
    signal ResultSrc_3: std_logic_vector(1 downto 0);
    signal target, res, add4_3, target_3, res_3, rd2_3, imm_3: std_logic_vector(31 downto 0);
    signal funct3_3: std_logic_vector(2 downto 0);
    signal wr_addr_3: std_logic_vector(4 downto 0);

    -- MEM/WB SIGNALS --
    signal MEM_data, add4_4, MEM_data_4, res_4, imm_4: std_logic_vector(31 downto 0);
    signal RegWrite_4: std_logic;
    signal ResultSrc_4: std_logic_vector(1 downto 0);
    signal wr_addr_4: std_logic_vector(4 downto 0);

    -- CONTROL UNIT SIGNALS --
    signal RegWrite, ALUSrc, MemRead, MemWrite, B, J, J_reg, ALUSrcA: std_logic;
    signal ResultSrc, ALUOp: std_logic_vector(1 downto 0);

begin

    -- IF STAGE --
    PCU: entity work.dff generic map(32) port map(clk=>clk, rst=>rst, q=>next_pc, d=>pc); -- PROGRAM COUNTER
    PCU_ADD4: entity work.adder port map(pc=>pc, imm=>(others=>'0'), ctrl_add=>'1', pc_next=>add4, ovf=>open); -- PC+4 UNIT
    IMEMU: entity work.imem generic map(FILENAME) port map(pc=>pc, instr=>instr); -- INSTRUCTION MEMORY
    next_pc <= add4 when taken_3='0' else target_3; -- PC MUX

    -- IF/ID REGISTER --
    process(clk, rst)
    begin
        if rst='1' then
            add4_1 <= (others=>'0');
            pc_1 <= (others=>'0');
            instr_1 <= (others=>'0');
        elsif clk='1' and clk'event then
            add4_1 <= add4;
            pc_1 <= pc;
            instr_1 <= instr;
        end if;
    end process;

    -- ID STAGE --
    funct3 <= instr_1(14 downto 12);
    CTRLU: entity work.control_unit port map(opcode=>instr_1(6 downto 0), RegWrite=>RegWrite, ALUSrc=>ALUSrc, MemRead=>MemRead, MemWrite=>MemWrite, B=>B, J=>J, J_reg=>J_reg, ResultSrc=>ResultSrc, ALUOp=>ALUOp, ALUSrcA=>ALUSrcA);
    ALUCTRLU: entity work.alu_control port map(ALUOp=>ALUOp, funct3=>funct3, funct7_5=>instr_1(30), op5=>instr_1(5), alu_ctrl=>alu_ctrl);
    REGU: entity work.reg_file port map(addr_read1=>instr_1(19 downto 15), addr_read2=>instr_1(24 downto 20), addr_wr=>wr_addr_4, clk=>clk, wr_en=>RegWrite_4, wr_data=>wb_data, data_rd1=>rd1, data_rd2=>rd2);
    IMMU: entity work.imm_gen port map(op=>instr_1, imm=>imm);
    wr_addr <= instr_1(11 downto 7);

    -- ID/EX REGISTER --
    process(clk, rst)
    begin
        if rst='1' then
            add4_2 <= (others=>'0');
            RegWrite_2 <= '0';
            ALUSrc_2 <= '0';
            MemRead_2 <= '0';
            MemWrite_2 <= '0';
            B_2 <= '0';
            J_2 <= '0';
            J_reg_2 <= '0';
            ResultSrc_2 <= "00";
            ALUSrcA_2 <= '0';
            pc_2 <= (others=>'0');
            alu_ctrl_2 <= (others=>'0');
            funct3_2 <= (others=>'0');
            rd1_2 <= (others=>'0');
            rd2_2 <= (others=>'0');
            imm_2 <= (others=>'0');
            wr_addr_2 <= (others=>'0');
        elsif clk='1' and clk'event then
            add4_2 <= add4_1;
            RegWrite_2 <= RegWrite;
            ALUSrc_2 <= ALUSrc;
            MemRead_2 <= MemRead;
            MemWrite_2 <= MemWrite;
            B_2 <= B;
            J_2 <= J;
            J_reg_2 <= J_reg;
            ResultSrc_2 <= ResultSrc;
            ALUSrcA_2 <= ALUSrcA;
            pc_2 <= pc_1;
            alu_ctrl_2 <= alu_ctrl;
            funct3_2 <= funct3;
            rd1_2 <= rd1;
            rd2_2 <= rd2;
            imm_2 <= imm;
            wr_addr_2 <= wr_addr;
        end if;
    end process;

    -- EX STAGE --
    PCU_IMM: entity work.adder port map(pc=>pc_2, imm=>imm_2, ctrl_add=>'0', pc_next=>addimm, ovf=>open);
    BLU: entity work.branch_logic_unit port map (J_reg=>J_reg_2, addimm=>addimm, J=>J_2, B=>B_2, f3_0=>funct3_2(0), f3_2=>funct3_2(2), zero=>zero, alu_res=>res(31 downto 1), taken=>taken, target=>target);
    ALUU: entity work.alu port map(a=>alu_A, b=>alu_B, ALUOp=>alu_ctrl_2, res=>res, ovf=>open, zero=>zero);
    alu_A <= pc_2 when ALUSrcA_2='1' else rd1_2;
    alu_B <= rd2_2 when ALUSrc_2='0' else imm_2;

    -- EX/MEM REGISTER --
    process(clk, rst)
    begin
        if rst='1' then
            add4_3 <= (others=>'0');
            MemRead_3 <= '0';
            MemWrite_3 <= '0';
            RegWrite_3 <= '0';
            ResultSrc_3 <= "00";
            funct3_3 <= (others=>'0');
            taken_3 <= '0';
            target_3 <= (others=>'0');
            res_3 <= (others=>'0');
            rd2_3 <= (others=>'0');
            imm_3 <= (others=>'0');
            wr_addr_3 <= (others=>'0');
        elsif clk='1' and clk'event then
            add4_3 <= add4_2;
            MemRead_3 <= MemRead_2;
            MemWrite_3 <= MemWrite_2;
            RegWrite_3 <= RegWrite_2;
            ResultSrc_3 <= ResultSrc_2;
            funct3_3 <= funct3_2;
            taken_3 <= taken;
            target_3 <= target;
            res_3 <= res;
            rd2_3 <= rd2_2;
            imm_3 <= imm_2;
            wr_addr_3 <= wr_addr_2;
        end if;
    end process;

    -- MEM STAGE --
    DMEMU: entity work.data_mem port map(clk=>clk, MemWrite=>MemWrite_3, MemRead=>MemRead_3, addr=>res_3, data_wr=>rd2_3, data_rd=>MEM_data, funct3=>funct3_3);

    -- MEM/WB STAGE --
    process(clk, rst)
    begin
        if rst='1' then
            add4_4 <= (others=>'0');
            RegWrite_4 <= '0';
            ResultSrc_4 <= "00";
            MEM_data_4 <= (others=>'0');
            res_4 <= (others=>'0');
            imm_4 <= (others=>'0');
            wr_addr_4 <= (others=>'0');
        elsif clk='1' and clk'event then
            add4_4 <= add4_3;
            RegWrite_4 <= RegWrite_3;
            ResultSrc_4 <= ResultSrc_3;
            MEM_data_4 <= MEM_data;
            res_4 <= res_3;
            imm_4 <= imm_3;
            wr_addr_4 <= wr_addr_3;
        end if;
    end process;

    -- WB STAGE --
    with ResultSrc_4 select wb_data <= res_4 when "00", 
                                    MEM_data_4 when "01", 
                                    add4_4 when "10",
                                    imm_4 when others;
                                    
    -- DEBUG --
    dbg <= xor wb_data; -- vivado fails if there is no output
--    pc_out <= pc;
--    instr_out <= instr;
--    alu_out <= res;

end architecture rtl;

