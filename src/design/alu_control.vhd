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
    constant ALU_AND: std_logic_vector(3 downto 0) := "0000";
    constant ALU_OR: std_logic_vector(3 downto 0) := "0001";
    constant ALU_ADD: std_logic_vector(3 downto 0) := "0010";
    constant ALU_SUB: std_logic_vector(3 downto 0) := "0110";
    constant ALU_LT: std_logic_vector(3 downto 0) := "0111";
begin
    process(ALUOp, funct3, funct7_5, op5) begin
        alu_ctrl <= ALU_ADD;
        case ALUOp is
            when "00" =>
                alu_ctrl <= ALU_ADD;
            when "01" =>
                alu_ctrl <= ALU_SUB;
            when "10" =>
                case funct3 is
                    when "000" =>
                        if op5 = '1' and funct7_5 = '1' then
                            alu_ctrl <= ALU_SUB;
                        else 
                            alu_ctrl <= ALU_ADD;
                        end if;
                    when "010" =>
                        alu_ctrl <= ALU_LT;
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