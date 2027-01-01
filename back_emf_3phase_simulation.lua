-- ==========================================
-- FEMM Magnetostatic (0 Hz): Quet Psi & Back-EMF
-- ==========================================
local fem_file      = "new_test.fem"   -- File da dat 0 Hz, dong 3 pha = 0 A
local out_csv       = "femm_back_emf_lua.csv"

local circuits      = {"Phase A", "Phase B", "Phase C"}
local rotor_group   = 1                     -- Group rotor (va phan luoi quay neu co)
local pole_pairs    = 7                     -- So doi cuc p (VD: 14-pole => p = 7)
local sym_factor    = 1.0                   -- He so nhan mo hinh doi xung (VD: 1/2 => 2.0)
local rpm           = 2000.0                -- Toc do quay khao sat

local elec_start    = 0.0
local elec_end      = 360.0
local elec_step     = 2.0                   -- Buoc goc dien (deg)

local PI            = 4.0 * atan(1.0)
local omega_m       = 2.0 * PI * rpm / 60.0

-- openfemm()
opendocument(fem_file)

-- Dam bao dong 3 pha = 0 A
for i = 1, 3 do
    mi_modifycircprop(circuits[i], 1, 0.0)
end

local theta_e_list  = {}
local theta_m_list  = {}
local psi_a_list    = {}
local psi_b_list    = {}
local psi_c_list    = {}

local prev_mech_deg = 0.0
local idx           = 0
local te            = elec_start

while te <= elec_end + 1e-9 do
    idx = idx + 1
    local tm = te / pole_pairs
    local delta_deg = tm - prev_mech_deg

    if abs(delta_deg) > 1e-12 then
        mi_selectgroup(rotor_group)
        mi_moverotate(0.0, 0.0, delta_deg)
        mi_clearselected()
        prev_mech_deg = tm
    end

    mi_analyze(1)       -- 1: an cua so solver
    mi_loadsolution()

    -- props[3] la flux linkage / quy uoc cua circuit (kiem chung 1 diem tren GUI)
    local _, _, flux_a = mo_getcircuitproperties(circuits[1])
    local _, _, flux_b = mo_getcircuitproperties(circuits[2])
    local _, _, flux_c = mo_getcircuitproperties(circuits[3])

    theta_e_list[idx] = te
    theta_m_list[idx] = tm
    psi_a_list[idx]   = flux_a * sym_factor
    psi_b_list[idx]   = flux_b * sym_factor
    psi_c_list[idx]   = flux_c * sym_factor

    mo_close()
    te = te + elec_step
end

local calc_emf = function(psi_arr, tm_deg_arr, pi_val, omega_val)
    local n = getn(psi_arr)
    local emf = {}
    local k = 1
    while k <= n do
        local dpsi, dtheta_rad
        if k == 1 then
            dpsi = psi_arr[2] - psi_arr[1]
            dtheta_rad = (tm_deg_arr[2] - tm_deg_arr[1]) * pi_val / 180.0
        elseif k == n then
            dpsi = psi_arr[n] - psi_arr[n - 1]
            dtheta_rad = (tm_deg_arr[n] - tm_deg_arr[n - 1]) * pi_val / 180.0
        else
            dpsi = psi_arr[k + 1] - psi_arr[k - 1]
            dtheta_rad = (tm_deg_arr[k + 1] - tm_deg_arr[k - 1]) * pi_val / 180.0
        end
        emf[k] = -(dpsi / dtheta_rad) * omega_val
        k = k + 1
    end
    return emf
end

local emf_a = calc_emf(psi_a_list, theta_m_list, PI, omega_m)
local emf_b = calc_emf(psi_b_list, theta_m_list, PI, omega_m)
local emf_c = calc_emf(psi_c_list, theta_m_list, PI, omega_m)


-- Ghi file CSV
local fh = openfile(out_csv, "w")
write(fh, "theta_elec_deg,theta_mech_deg,psi_A_Wb,psi_B_Wb,psi_C_Wb,emf_A_V,emf_B_V,emf_C_V\n")
for k = 1, idx do
    write(fh, format("%.4f,%.6f,%.8e,%.8e,%.8e,%.6f,%.6f,%.6f\n",
        theta_e_list[k], theta_m_list[k],
        psi_a_list[k], psi_b_list[k], psi_c_list[k],
        emf_a[k], emf_b[k], emf_c[k]
    ))
end
closefile(fh)

messagebox("Hoan tat! Da xuat " .. out_csv .. " (" .. idx .. " buoc).")
