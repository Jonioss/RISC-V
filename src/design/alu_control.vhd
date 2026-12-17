library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu_control is
    port(ALUOp: in std_logic_vector(1 downto 0);
    funct3: in std_logic_vector(2 downto 0);
    funct7_5: in std_logic;
    op5: in std_logic; -- opcode(5)
    alu_ctrl: out std_logic_vector(3 downto 0));
end entity alu_control;

architecture rtl of alu_control is
    -- ALU CODES --
    constant ALU_AND: std_logic_vector(3 downto 0) := "0111";
    constant ALU_OR: std_logic_vector(3 downto 0) := "0110";
    constant ALU_XOR: std_logic_vector(3 downto 0) := "0100";
    constant ALU_ADD: std_logic_vector(3 downto 0) := "0000";
    constant ALU_SUB: std_logic_vector(3 downto 0) := "1000";
    constant ALU_SLL: std_logic_vector(3 downto 0) := "0001";
    constant ALU_SRL: std_logic_vector(3 downto 0) := "0101";
    constant ALU_SRA: std_logic_vector(3 downto 0) := "1101";
    constant ALU_SLT: std_logic_vector(3 downto 0) := "0010";
    constant ALU_SLTU: std_logic_vector(3 downto 0) := "1010";

begin
    -- ALU CONTROL PROCESS --
    process(ALUOp, funct3, funct7_5, op5) 
    begin
        case ALUOp is
            when "00" =>
                alu_ctrl <= ALU_ADD;
            when "01" =>
                if funct3="000" or funct3="001" then
                    alu_ctrl <= ALU_SUB;
                elsif funct3="100" or funct3="101" then
                    alu_ctrl <= ALU_SLT;
                elsif funct3="110" or funct3="111" then
                    alu_ctrl <= ALU_SLTU;
                else
                    alu_ctrl <= ALU_ADD;
                end if;
            when "10" =>
                case funct3 is
                    when "000" =>
                        if op5 = '1' and funct7_5 = '1' then
                            alu_ctrl <= ALU_SUB;
                        else 
                            alu_ctrl <= ALU_ADD;
                        end if;
                    when "001" =>
                        alu_ctrl <= ALU_SLL;
                    when "010" =>
                        alu_ctrl <= ALU_SLT;
                    when "011" =>
                        alu_ctrl <= ALU_SLTU;
                    when "100" =>
                        alu_ctrl <= ALU_XOR;
                    when "101" =>
                        alu_ctrl <= ALU_SRL when funct7_5='0' else ALU_SRA;
                    when "110" =>
                        alu_ctrl <= ALU_OR;
                    when "111" =>
                        alu_ctrl <= ALU_AND;
                    when others =>
                        alu_ctrl <= ALU_ADD;
                end case;
            when others =>
                alu_ctrl <= ALU_ADD;
        end case;
    end process;
end architecture;