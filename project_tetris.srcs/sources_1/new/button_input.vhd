library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

----------------------------------------------------------------------------------
-- Entity: button_input
-- Description: Debounces push buttons on the Basys 3 board (Up, Down, Left,
--              Right, Center) and generates clean active-high pulses via
--              rising-edge detection. Each pulse is stretched to 8 cycles of
--              the 100 MHz clock (2 cycles of tetris_main's 25 MHz clk2) so
--              button presses are never missed across the divided clock.
----------------------------------------------------------------------------------
entity button_input is
    Port (
        clk         : in  STD_LOGIC; -- 100 MHz system clock from Basys 3
        btnU        : in  STD_LOGIC; -- Up button (Rotate / Start game)
        btnD        : in  STD_LOGIC; -- Down button (Soft drop)
        btnL        : in  STD_LOGIC; -- Left button (Move left)
        btnR        : in  STD_LOGIC; -- Right button (Move right)
        btnC        : in  STD_LOGIC; -- Center button (Reset)
        pulse_spin  : out STD_LOGIC; -- Active-high pulse for Rotate/Start
        pulse_down  : out STD_LOGIC; -- Active-high pulse for Soft Drop
        pulse_left  : out STD_LOGIC; -- Active-high pulse for Move Left
        pulse_right : out STD_LOGIC; -- Active-high pulse for Move Right
        pulse_reset : out STD_LOGIC  -- Active-high pulse for Reset
    );
end button_input;

architecture Behavioral of button_input is

    -- Debounce parameter for ~10 ms at 100 MHz clock (1,000,000 cycles)
    constant COUNT_MAX   : integer := 1000000;
    constant COUNT_WIDTH : integer := 20;

    -- Hold pulse HIGH for 8 cycles of 100 MHz clk (80 ns = 2 cycles of 25 MHz clk2)
    constant PULSE_HOLD_CYCLES : unsigned(3 downto 0) := to_unsigned(7, 4);

    component debouncer is
        Generic (
            COUNT_MAX   : integer := 255;
            COUNT_WIDTH : integer := 8
        );
        Port (
            clk : in  STD_LOGIC;
            I   : in  STD_LOGIC;
            O   : out STD_LOGIC
        );
    end component;

    signal db_u, db_d, db_l, db_r, db_c : STD_LOGIC := '0';
    signal prev_u, prev_d, prev_l, prev_r, prev_c : STD_LOGIC := '0';

    signal cnt_u, cnt_d, cnt_l, cnt_r, cnt_c : unsigned(3 downto 0) := (others => '0');

    signal pulse_spin_reg  : STD_LOGIC := '0';
    signal pulse_down_reg  : STD_LOGIC := '0';
    signal pulse_left_reg  : STD_LOGIC := '0';
    signal pulse_right_reg : STD_LOGIC := '0';
    signal pulse_reset_reg : STD_LOGIC := '0';

begin

    pulse_spin  <= pulse_spin_reg;
    pulse_down  <= pulse_down_reg;
    pulse_left  <= pulse_left_reg;
    pulse_right <= pulse_right_reg;
    pulse_reset <= pulse_reset_reg;

    -- Instansiasi modul debouncer untuk masing-masing tombol fisik Basys 3
    deb_u : debouncer
        generic map (
            COUNT_MAX   => COUNT_MAX,
            COUNT_WIDTH => COUNT_WIDTH
        )
        port map (
            clk => clk,
            I   => btnU,
            O   => db_u
        );

    deb_d : debouncer
        generic map (
            COUNT_MAX   => COUNT_MAX,
            COUNT_WIDTH => COUNT_WIDTH
        )
        port map (
            clk => clk,
            I   => btnD,
            O   => db_d
        );

    deb_l : debouncer
        generic map (
            COUNT_MAX   => COUNT_MAX,
            COUNT_WIDTH => COUNT_WIDTH
        )
        port map (
            clk => clk,
            I   => btnL,
            O   => db_l
        );

    deb_r : debouncer
        generic map (
            COUNT_MAX   => COUNT_MAX,
            COUNT_WIDTH => COUNT_WIDTH
        )
        port map (
            clk => clk,
            I   => btnR,
            O   => db_r
        );

    deb_c : debouncer
        generic map (
            COUNT_MAX   => COUNT_MAX,
            COUNT_WIDTH => COUNT_WIDTH
        )
        port map (
            clk => clk,
            I   => btnC,
            O   => db_c
        );

    -- Rising-edge detection + 8-cycle pulse stretcher untuk domain clk2 (25 MHz)
    process(clk)
    begin
        if rising_edge(clk) then
            -- Up button (Rotate / Start)
            if db_u = '1' and prev_u = '0' then
                cnt_u          <= PULSE_HOLD_CYCLES;
                pulse_spin_reg <= '1';
            elsif cnt_u /= 0 then
                cnt_u          <= cnt_u - 1;
                pulse_spin_reg <= '1';
            else
                pulse_spin_reg <= '0';
            end if;

            -- Down button (Soft drop)
            if db_d = '1' and prev_d = '0' then
                cnt_d          <= PULSE_HOLD_CYCLES;
                pulse_down_reg <= '1';
            elsif cnt_d /= 0 then
                cnt_d          <= cnt_d - 1;
                pulse_down_reg <= '1';
            else
                pulse_down_reg <= '0';
            end if;

            -- Left button (Move left)
            if db_l = '1' and prev_l = '0' then
                cnt_l          <= PULSE_HOLD_CYCLES;
                pulse_left_reg <= '1';
            elsif cnt_l /= 0 then
                cnt_l          <= cnt_l - 1;
                pulse_left_reg <= '1';
            else
                pulse_left_reg <= '0';
            end if;

            -- Right button (Move right)
            if db_r = '1' and prev_r = '0' then
                cnt_r           <= PULSE_HOLD_CYCLES;
                pulse_right_reg <= '1';
            elsif cnt_r /= 0 then
                cnt_r           <= cnt_r - 1;
                pulse_right_reg <= '1';
            else
                pulse_right_reg <= '0';
            end if;

            -- Center button (Reset)
            if db_c = '1' and prev_c = '0' then
                cnt_c           <= PULSE_HOLD_CYCLES;
                pulse_reset_reg <= '1';
            elsif cnt_c /= 0 then
                cnt_c           <= cnt_c - 1;
                pulse_reset_reg <= '1';
            else
                pulse_reset_reg <= '0';
            end if;

            prev_u <= db_u;
            prev_d <= db_d;
            prev_l <= db_l;
            prev_r <= db_r;
            prev_c <= db_c;
        end if;
    end process;

end Behavioral;
