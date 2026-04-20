local QBCore = exports['qb-core']:GetCoreObject()
-- هنا جبت Core Object من qb-core
-- هذا السطر يخليك تستخدم فنكشنات QBCore داخل الملف
-- مثل SpawnVehicle و Notify و GetPlate

local SpawnedPed = nil
-- متغير نخزن فيه البيد اللي سويناه
-- ليش؟ عشان نرجع له بعدين لو احتجنا نحذفه وقت restart للريسورس


local function LoadModel(model)
    -- هذي دالة مساعدة. كل شغلها تحمل الموديل قبل استخدامه
    -- الموديل ممكن يجيك كنص مثل 'a_m_y_business_01'
    -- أو كـ hash number

    local modelHash = type(model) == 'number' and model or joaat(model)
    -- هنا قلنا:
    -- إذا الموديل أصلا رقم، خله مثل ما هو
    -- وإذا كان نص، حوله إلى hash باستخدام joaat

    RequestModel(modelHash)
    -- اطلب من اللعبة تحميل الموديل في الذاكرة

    while not HasModelLoaded(modelHash) do
        Wait(10)
    end
    -- هنا ننتظر لين يتحمل الموديل فعليا
    -- لو ما انتظرت، ممكن CreatePed أو CreateVehicle يفشل أو يطلع بغلط

    return modelHash
    -- نرجع الـ hash الجاهز عشان نستخدمه بعدين
end


local function OpenVehicleMenu()
    -- هذي الدالة تفتح المنيو حق السيارات

    local menu = {
        {
            header = 'Vehicle Spawner',
            isMenuHeader = true
        }
    }
    -- هنا سوينا أول عنصر في المنيو
    -- هذا مجرد عنوان فوق
    -- isMenuHeader = true يعني هذا مو زر قابل للضغط
    -- مجرد هيدر

    for _, vehicle in ipairs(Config.Vehicles) do
        -- هنا نلف على كل السيارات اللي موجودة في الكونفق

        menu[#menu + 1] = {
            header = vehicle.label,
            txt = 'Spawn ' .. vehicle.label,
            params = {
                event = 'nd_pedgarage:client:spawnVehicle',
                args = {
                    model = vehicle.model
                }
            }
        }
        -- لكل سيارة:
        -- header = الاسم اللي يظهر في المنيو
        -- txt = وصف بسيط تحت الاسم
        -- params.event = الإيفنت اللي يشتغل إذا ضغط عليها اللاعب
        -- params.args = البيانات اللي بتنرسل مع الإيفنت
        -- هنا أرسلنا model عشان نفس الإيفنت يشتغل على أي سيارة
    end

    menu[#menu + 1] = {
        header = 'Close',
        txt = 'Close menu'
    }
    -- خيار أخير شكلي للإغلاق
    -- بعض الناس يضيفون params خاصة للإغلاق
    -- لكن qb-menu غالبا يقدر يتسكر من الرجوع أو ESC

    exports['qb-menu']:openMenu(menu)
    -- هنا فعليا فتحنا المنيو
    -- وأرسلنا له الجدول كامل
end


local function SpawnGaragePed()
    -- هذي الدالة مسؤولة عن إنشاء البيد نفسه وربطه بالتارقت

    local model = LoadModel(Config.Ped.model)
    -- نجيب موديل البيد من الكونفق ونحمله

    local coords = Config.Ped.coords
    -- نجيب الإحداثيات من الكونفق
    -- غالبا vector4 يعني x y z w
    -- w هو heading

    SpawnedPed = CreatePed(0, model, coords.x, coords.y, coords.z - 1.0, coords.w, false, true)
    -- هنا سوينا Spawn للبيد
    -- 0 هذا pedType
    -- model هو الموديل المحمل
    -- coords.x y z المكان
    -- coords.z - 1.0 أحيانا ننقص شوي عشان البيد يثبت على الأرض صح
    -- coords.w هو اتجاه البيد
    -- false, true إعدادات للشبكة والسكربت

    SetEntityInvincible(SpawnedPed, true)
    -- يخلي البيد ما يتضرر

    SetBlockingOfNonTemporaryEvents(SpawnedPed, true)
    -- يخلي البيد يتجاهل الأحداث العشوائية
    -- مثل خوف، هروب، ردات فعل على الناس والسيارات

    FreezeEntityPosition(SpawnedPed, true)
    -- يجمد البيد في مكانه
    -- ما يتحرك من مكانه

    if Config.Ped.scenario then
        TaskStartScenarioInPlace(SpawnedPed, Config.Ped.scenario, 0, true)
    end
    -- إذا حطيت scenario في الكونفق
    -- مثل WORLD_HUMAN_CLIPBOARD
    -- يبدأ البيد يسوي الحركة نفسها وهو واقف في مكانه

    exports['qb-target']:AddTargetEntity(SpawnedPed, {
        options = {
            {
                type = 'client',
                icon = 'fas fa-car',
                label = 'Open Vehicle Menu',
                action = function()
                    OpenVehicleMenu()
                end
            }
        },
        distance = 2.0
    })
    -- هنا ربطنا qb-target على هذا البيد نفسه
    -- AddTargetEntity يعني التفاعل مربوط على هذا الكيان بالتحديد
    -- options = الخيارات اللي تظهر وقت التارقت
    -- type = client يعني الشغل هنا client side
    -- icon = أيقونة FontAwesome
    -- label = النص اللي يظهر للاعب
    -- action = الدالة اللي تشتغل وقت الضغط
    -- هنا إذا اللاعب ضغط، نفتح المنيو
    -- distance = لازم يكون اللاعب قريب بهذا المقدار عشان يتفاعل

    SetModelAsNoLongerNeeded(model)
    -- بعد ما خلصنا من إنشاء البيد
    -- نقول للعبة خلاص ما عاد نحتاج نحتفظ بالموديل محجوز لهذا السكربت
end


RegisterNetEvent('nd_pedgarage:client:spawnVehicle', function(data)
    -- هذا الإيفنت اللي يشتغل بعد اختيار السيارة من المنيو
    -- data تجي من params.args اللي أرسلناها من qb-menu

    local model = data.model
    -- نطلع موديل السيارة اللي اختاره اللاعب

    local coords = Config.VehicleSpawn
    -- نجيب مكان سباون السيارة من الكونفق

    if IsAnyVehicleNearPoint(coords.x, coords.y, coords.z, 3.0) then
        QBCore.Functions.Notify('Spawn point is blocked', 'error')
        return
    end
    -- هنا تحقق مهم
    -- إذا فيه سيارة قريبة من نقطة السبوان
    -- نوقف العملية
    -- هذا يمنع السيارات تتسبن فوق بعض

    QBCore.Functions.SpawnVehicle(model, function(vehicle)
        -- هنا نستخدم فنكشن QBCore الجاهزة لسباون السيارة
        -- أول بارامتر موديل السيارة
        -- ثاني بارامتر callback
        -- يعني بعد ما تنخلق السيارة فعليا، نفذ اللي داخل هذا البلوك

        SetEntityHeading(vehicle, coords.w)
        -- نضبط اتجاه السيارة حسب heading الموجود في الكونفق

        SetVehicleNumberPlateText(vehicle, 'NERD' .. math.random(100, 999))
        -- نعطي السيارة لوحة عشوائية تبدأ بـ NERD

        SetVehicleEngineOn(vehicle, true, true)
        -- نشغل المكينة مباشرة

        TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)
        -- يدخل اللاعب مباشرة في السيارة
        -- -1 يعني مقعد السائق

        TriggerEvent('vehiclekeys:client:SetOwner', QBCore.Functions.GetPlate(vehicle))
        -- هنا نعطي ملكية السيارة لسكربت المفاتيح
        -- GetPlate يجيب رقم اللوحة من السيارة نفسها

        TriggerEvent('vehiclekeys:client:GiveKeys', QBCore.Functions.GetPlate(vehicle))
        -- هذا السطر يعتمد على سكربت المفاتيح اللي عندك
        -- بعض الأنظمة ما فيها GiveKeys بهذا الاسم
        -- كثير setups يكفيها SetOwner فقط

        QBCore.Functions.Notify(model .. ' spawned successfully', 'success')
        -- إشعار نجاح للاعب
    end, coords, true)
    -- coords = مكان السبوان
    -- true = السيارة networked
end)


CreateThread(function()
    SpawnGaragePed()
end)
-- أول ما الريسورس يشتغل
-- هذا الثريد ينفذ SpawnGaragePed
-- يعني البيد يطلع تلقائي أول ما يتشغل السكربت


AddEventHandler('onResourceStop', function(resourceName)
    -- هذا event يشتغل إذا وقف الريسورس

    if resourceName ~= GetCurrentResourceName() then return end
    -- نتأكد إن اللي وقف هو نفس هذا الريسورس
    -- مو ريسورس ثاني

    if SpawnedPed and DoesEntityExist(SpawnedPed) then
        DeletePed(SpawnedPed)
    end
    -- إذا البيد موجود
    -- احذفه
    -- هذا يمنع تكرار البيد لو سويت restart للريسورس
end)

print("Nerd")