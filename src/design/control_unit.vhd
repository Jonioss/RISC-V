library ieee;
use ieee.std_logic_1164.all;

entity control_unit is
    port (opcode: in std_logic_vector(6 downto 0);
    RegWrite, ALUSrc, MemRead, MemWrite, B, J, J_reg, ALUSrcA: out std_logic;
    ResultSrc, ALUOp: out std_logic_vector(1 downto 0));
end entity control_unit;

architecture rtl of control_unit is

    -- OPCODES --
    constant R: std_logic_vector(6 downto 0) := "0110011";
    constant I: std_logic_vector(6 downto 0) := "0010011";
    constant LD: std_logic_vector(6 downto 0) := "0000011";
    constant ST: std_logic_vector(6 downto 0) := "0100011";
    constant BR: std_logic_vector(6 downto 0) := "1100011";
    constant JL: std_logic_vector(6 downto 0) := "1101111";
    constant JLR: std_logic_vector(6 downto 0) := "1100111";
    constant LUI: std_logic_vector(6 downto 0) := "0110111";
    constant AUIPC: std_logic_vector(6 downto 0) := "0010111";

begin
    -- PROCESS FOR DECODING THE INSTRUCTIONS --
    process(opcode) begin
        RegWrite <= '0';
        ALUSrc <= '0';
        MemRead <= '0';
        MemWrite <= '0';
        ResultSrc <= "00";
        B <= '0';
        J <= '0';
        J_reg <= '0';
        ALUSrcA <= '0';
        ALUOp <= "00";

        case opcode is
            when R =>
                RegWrite <= '1';
                ALUOp <= "10";
            when I =>
                RegWrite <= '1';
                ALUSrc <= '1';
                ALUOp <= "10";
            when LD =>
                RegWrite <= '1';
                ALUSrc <= '1';
                MemRead <= '1';
                ResultSrc <= "01"; -- Memory
                -- ALUOp is already in add mode from <="00"
            when ST =>
                ALUSrc <= '1';
                MemWrite <= '1';
            when BR => 
                B <= '1';
                ALUOp <= "01"; -- for comparison when BEQ, BNE
            when JL =>
                RegWrite <= '1';
                ResultSrc <= "10"; -- load PC to register to remember
                J <= '1';
            when JLR =>
                RegWrite <= '1';
                ALUSrc <= '1';
                ResultSrc <= "10"; -- load PC to register to remember
                J <= '1';
                J_reg <= '1';
            when LUI =>
                RegWrite <= '1';
                ResultSrc <= "11"; -- Immediate
            when AUIPC =>
                ALUSrcA <= '1'; -- choose pc for A instead of register
                RegWrite <= '1';
                ALUSrc <= '1';
            when others =>
                null; -- Unsupported; behave as NOP
        end case;
    end process;
end architecture;
