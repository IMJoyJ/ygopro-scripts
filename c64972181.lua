--ハーピィ・レディ－華麗なる分身－
local s,id,o=GetID()
-- 初始化卡片效果：注册场上·墓地当作「鹰身女郎」使用的永续效果，以及①的手卡特招起动效果和②的特招成功时卡组等处特招5星「鹰身」怪兽的诱发效果。
function s.initial_effect(c)
	-- 注册卡名变更效果：使此卡在怪兽区域或墓地存在时卡名当作「鹰身女郎」(76812113)使用。
	aux.EnableChangeCode(c,76812113,LOCATION_MZONE+LOCATION_GRAVE)
	-- ①：自己场上有风属性或地属性怪兽存在的场合才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg1)
	e1:SetOperation(s.spop1)
	c:RegisterEffect(e1)
	-- ②：这张卡特殊召唤的场合才能发动。从自己的手卡·卡组·墓地把最多2只5星「鹰身」怪兽特殊召唤。这个效果的发动后，直到回合结束时自己不是风属性·地属性怪兽不能特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.sptg2)
	e2:SetOperation(s.spop2)
	c:RegisterEffect(e2)
end
-- ①效果检查过滤函数：筛选己方场上表侧表示的风属性或地属性怪兽。
function s.cfilter(c)
	return c:IsAttribute(ATTRIBUTE_WIND+ATTRIBUTE_EARTH) and c:IsFaceup()
end
-- ①效果发动检查前半段：确认己方场上存在风/地属性表侧怪兽、怪兽区有空位且自身可被特殊召唤。
function s.sptg1(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查己方怪兽区是否存在表侧表示的风属性或地属性怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 检查己方怪兽区是否至少有1个可用空格。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 声明本次操作包含将手卡的这张卡特殊召唤的信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,LOCATION_HAND)
end
-- ①效果处理：若手卡的这张卡仍与当前连锁相关，则将其表侧表示特殊召唤到己方场上。
function s.spop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		-- 将这张卡从手卡以表侧表示特殊召唤到己方场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果特招过滤函数：筛选等级为5的「鹰身」字段且可被特殊召唤的怪兽。
function s.spfilter(c,e,tp)
	return c:IsLevel(5) and c:IsSetCard(0x64) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果发动检查前半段：确认手卡·卡组·墓地存在符合条件的5星「鹰身」怪兽且己方怪兽区有空位。
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方手卡·卡组·墓地是否存在5星「鹰身」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp)
		-- 检查己方怪兽区是否仍有空位以完成特殊召唤条件判断。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
	-- 声明本次操作包含从手卡·卡组·墓地特殊召唤怪兽的信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE)
end
-- ②效果处理：从手卡·卡组·墓地特招1~2只5星「鹰身」怪兽（受青眼精灵龙与空位限制），并附加回合结束前仅能特招风/地属性的自肃。
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取己方怪兽区当前的可用空位数。
	local ct=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ct>0 then
		-- 获取手卡·卡组·墓地中不受「王家长眠之谷」影响且符合条件的5星「鹰身」怪兽组。
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,nil,e,tp)
		if g:GetCount()>0 then
			local maxct=2
			-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
			if Duel.IsPlayerAffectedByEffect(tp,59822133) then maxct=1 end
			maxct=math.min(maxct,ct)
			-- 提示玩家选择要特殊召唤的5星「鹰身」怪兽。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local sg=g:Select(tp,1,maxct,nil)
			if sg:GetCount()>0 then
				-- 将选中的5星「鹰身」怪兽以表侧表示特殊召唤到己方场上。
				Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
			end
		end
	end
	local c=e:GetHandler()
	-- 这个效果的发动后，直到回合结束时自己不是风属性或地属性怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(function(_e,_c) return not (_c:IsAttribute(ATTRIBUTE_WIND+ATTRIBUTE_EARTH)) end)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为玩家tp注册持续至回合结束的属性特殊召唤自肃效果。
	Duel.RegisterEffect(e1,tp)
end
