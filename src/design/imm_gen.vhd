library ieee;
use ieee.std_logic_1164.all;

entity imm_gen is
    -- 32-BIT IMMEDIATE GENERATOR --
    port(op: in std_logic_vector(31 downto 0); -- OPCODE
    imm: out std_logic_vector(31 downto 0)); -- IMMEDIATE OUTPUT
end entity imm_gen;

architecture rtl of imm_gen is

    -- TYPE OF OPERATION, NEEDED TO DECODE IMMEDIATE --
    constant I: std_logic_vector(6 downto 0) := "0010011";
    constant LD: std_logic_vector(6 downto 0) := "0000011";
    constant ST: std_logic_vector(6 downto 0) := "0100011";
    constant BR: std_logic_vector(6 downto 0) := "1100011";
    constant JL: std_logic_vector(6 downto 0) := "1101111";
    constant JLR: std_logic_vector(6 downto 0) := "1100111";
    constant LUI: std_logic_vector(6 downto 0) := "0110111";
    constant AUIPC: std_logic_vector(6 downto 0) := "0010111";

begin
    -- PROCESS TO DECODE OPCODE AND GENERATE THE IMMEDIATE --
    process(op) begin
        case op(6 downto 0) is
            when I | LD | JLR =>
                imm <= std_logic_vector'(19 downto 0 => op(31)) & op(31 downto 20); -- OPCODE(31) IS SIGN
            when ST =>
                imm <= std_logic_vector'(19 downto 0 => op(31)) & op(31 downto 25) & op(11 downto 7);
            when BR =>
                imm <= std_logic_vector'(18 downto 0 => op(31)) & op(31) & op(7) & op(30 downto 25) & op(11 downto 8) & '0';
            when LUI | AUIPC =>
                imm <= op(31 downto 12) & x"000";
            when JL =>
                imm <= std_logic_vector'(10 downto 0 => op(31)) & op(31) & op(19 downto 12) & op(20) & op(30 downto 21) & '0';
            when others =>
                imm <= (others => '0');
        end case;
    end process;
end architecture;
