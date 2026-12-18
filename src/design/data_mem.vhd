library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity data_mem is
    -- DATA MEMORY: 256 CELLS OF 32-BIT WORDS = 1 KILOBYTE --
    port(clk, MemWrite, MemRead: in std_logic;
    addr, data_wr: in std_logic_vector(31 downto 0);
    funct3: in std_logic_vector(2 downto 0);
    data_rd: out std_logic_vector(31 downto 0));
end entity;

architecture rtl of data_mem is
    
    type mem_arr is array(0 to 255) of std_logic_vector(31 downto 0); -- MEMORY
    signal mem: mem_arr := (others => (others => '0')); -- MEMORY SIGNAL

    -- onehot logic for which byte or halfword to store --
    signal wr_bit: std_logic_vector(3 downto 0);
    signal wdata: std_logic_vector(31 downto 0);

begin

    -- DATA MEMORY IS A CLOCKED PROCESS --
    CLOCK_PROC:
    process(clk)
    begin
        if rising_edge(clk) then
            for i in 0 to 3 loop
                if wr_bit(i) = '1' then -- ONLY WRITE IF YOU CAN WRITE 
                    mem(to_integer(unsigned(addr(9 downto 2))))(8*i+7 downto 8*i) <= wdata(8*i+7 downto 8*i);
                end if;
            end loop;
        end if;
    end process;

    -- sb, sh, sw --
    STORE_PROC:
    process(all)
        variable imm_var: integer range 0 to 3;
    begin
        imm_var := to_integer(unsigned(addr(1 downto 0)));
        wr_bit <= "0000";
        wdata <= data_wr;
        if MemWrite='1' then
            case funct3 is
                when "000" => -- sb
                    wdata <= data_wr(7 downto 0) & data_wr(7 downto 0) & data_wr(7 downto 0) & data_wr(7 downto 0);
                    wr_bit(imm_var) <= '1';
                when "001" => -- sh
                    wdata <= data_wr(15 downto 0) & data_wr(15 downto 0);
                    if addr(1)='0' then
                        wr_bit(1 downto 0) <= "11";
                    else
                        wr_bit(3 downto 2) <= "11";
                    end if;
                when "010" => -- sw
                    wdata <= data_wr;
                    wr_bit <= "1111";
                when others =>
                    null;
            end case;
        end if;
    end process;

    -- lb, lh, lw, lbu, lhu --
    LOAD_PROC:
    process(all)
        variable imm_var: integer range 0 to 3;
        variable data: std_logic_vector(31 downto 0);
        variable fill_bit: std_logic;
        variable byte: std_logic_vector(7 downto 0);
        variable halfword: std_logic_vector(15 downto 0);
    begin
        imm_var := to_integer(unsigned(addr(1 downto 0)));
        data_rd <= (others => '0');
        data := mem(to_integer(unsigned(addr(9 downto 2))));
        if MemRead='1' then
            case funct3(1 downto 0) is
                when "00" =>
                    byte := data(8*imm_var+7 downto 8*imm_var);
                    fill_bit := byte(7) and not funct3(2);
                    data_rd <= (31 downto 8 => fill_bit) & byte;
                when "01" =>
                    if addr(1)='0' then
                        halfword := data(15 downto 0);
                    else 
                        halfword := data(31 downto 16);
                    end if;
                    fill_bit := halfword(15) and not funct3(2);
                    data_rd <= (31 downto 16 => fill_bit) & halfword;
                when "10" => 
                    data_rd <= data;
                when others =>
                    data_rd <= (others=>'0');
            end case;
        end if;
    end process;

end architecture;
