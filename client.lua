local knownHashes = {}
local previewObject = nil
local previewName = nil

for _, shell in ipairs(ShellCatalog) do
    knownHashes[joaat(shell.model)] = shell.model
end

local function inform(message)
    print('[sn_shell_fix] ' .. message)
    TriggerEvent('chat:addMessage', {
        color = { 85, 205, 255 },
        args = { 'Shell Fix', message }
    })
end

RegisterNetEvent('sn_shell_fix:message', function(message)
    inform(message)
end)

local function removePreview()
    if previewObject and DoesEntityExist(previewObject) then
        SetEntityAsMissionEntity(previewObject, true, true)
        DeleteEntity(previewObject)
    end
    previewObject = nil
    previewName = nil
end

RegisterNetEvent('sn_shell_fix:startPreview', function(model)
    removePreview()

    local hash = joaat(model)
    if not IsModelInCdimage(hash) or not IsModelValid(hash) then
        inform('Model is not streamed on your client: ' .. model ..
            '. Verify the pack is started before the housing script.')
        return
    end

    RequestModel(hash)
    local start = GetGameTimer()

    while not HasModelLoaded(hash) do
        if GetGameTimer() - start > 8000 then
            SetModelAsNoLongerNeeded(hash)
            inform('Timed out loading ' .. model)
            return
        end
        Wait(0)
    end

    local ped = PlayerPedId()
    local current = GetEntityCoords(ped)
    local forward = GetEntityForwardVector(ped)
    local origin = current + forward * 12.0

    -- Local, temporary preview: only this admin sees the object.
    local object = CreateObjectNoOffset(
        hash, origin.x, origin.y, origin.z - 1.0, false, false, false
    )
    SetModelAsNoLongerNeeded(hash)

    if not object or object == 0 or not DoesEntityExist(object) then
        inform('Could not create preview object for ' .. model)
        return
    end

    SetEntityAsMissionEntity(object, true, true)
    SetEntityHeading(object, 0.0)
    FreezeEntityPosition(object, true)
    RequestCollisionAtCoord(origin.x, origin.y, origin.z)

    previewObject = object
    previewName = model

    inform(model .. ' spawned locally about 12m ahead. Use txAdmin noclip ' ..
        'to stand inside at the exit door, face inward, then type /sncapture. ' ..
        'Use /snendpreview when done.')
end)

local function findNearestShell()
    local player = PlayerPedId()
    local position = GetEntityCoords(player)
    local closestObject, closestName, closestDist = nil, nil, 200.0

    for _, object in ipairs(GetGamePool('CObject')) do
        if DoesEntityExist(object) then
            local name = knownHashes[GetEntityModel(object)]
            if name then
                local distance = #(GetEntityCoords(object) - position)
                if distance < closestDist then
                    closestObject, closestName, closestDist = object, name, distance
                end
            end
        end
    end

    return closestObject, closestName
end

local function round(v)
    local scaled = v * 100000.0
    if scaled >= 0 then
        return math.floor(scaled + 0.5) / 100000.0
    end
    return math.ceil(scaled - 0.5) / 100000.0
end

RegisterCommand('snpreview', function(_, args)
    if not args[1] then
        inform('Usage: /snpreview <exact_model_name>')
        return
    end
    TriggerServerEvent('sn_shell_fix:requestPreview', args[1])
end, false)

RegisterCommand('sncapture', function(_, args)
    local ped = PlayerPedId()
    if not DoesEntityExist(ped) then return end

    local shell = nil
    local model = nil

    if previewObject and DoesEntityExist(previewObject) then
        shell = previewObject
        model = previewName
    else
        shell, model = findNearestShell()
    end

    if not shell or not model then
        inform('No supported shell nearby. Spawn one with /snpreview <model> ' ..
            'or stand inside a shell that is already spawned.')
        return
    end

    local position = GetEntityCoords(ped)
    local relative = GetOffsetFromEntityGivenWorldCoords(
        shell, position.x, position.y, position.z
    )

    local zAdjustment = tonumber(args[1]) or 0.0
    local headingAdjustment = tonumber(args[2]) or 0.0

    local offset = {
        x = round(relative.x),
        y = round(relative.y),
        z = round(relative.z + zAdjustment),
        w = round((GetEntityHeading(ped) - GetEntityHeading(shell)
            + headingAdjustment) % 360.0)
    }

    inform(string.format('Measuring %s: vec4(%.3f, %.3f, %.3f, %.1f).',
        model, offset.x, offset.y, offset.z, offset.w))
    TriggerServerEvent('sn_shell_fix:save', model, offset)
end, false)

RegisterCommand('snendpreview', function()
    removePreview()
    inform('Local shell preview removed.')
end, false)

RegisterCommand('sncalstatus', function()
    TriggerServerEvent('sn_shell_fix:requestStatus')
end, false)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        removePreview()
    end
end)
