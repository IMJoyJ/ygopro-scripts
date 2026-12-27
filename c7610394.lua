--眷現の呪眼
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：在自己场上把1只「咒眼之眷属衍生物」（恶魔族·暗·1星·攻/守400）特殊召唤。自己的魔法与陷阱区域有「太阴之咒眼」存在的场合，这个效果特殊召唤的数量可以变成2只。这张卡的发动后，直到回合结束时自己不是恶魔族怪兽不能特殊召唤。
-- ②：把墓地的这张卡除外才能发动。这个回合，自己场上的「咒眼」魔法·陷阱卡不会成为对方的效果的对象。
function c7610394.initial_effect(c)
	-- ①：在自己场上把1只「咒眼之眷属衍生物」（恶魔族·暗·1星·攻/守400）特殊召唤。自己的魔法与陷阱区域有「太阴之咒眼」存在的场合，这个效果特殊召唤的数量可以变成2只。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(7610394,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,7610394)
	e1:SetTarget(c7610394.target)
	e1:SetOperation(c7610394.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外才能发动。这个回合，自己场上的「咒眼」魔法·陷阱卡不会成为对方的效果的对象。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(7610394,1))
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,7610395)
	-- 设置代价：将墓地的这张卡除外。
	e2:SetCost(aux.bfgcost)
	e2:SetOperation(c7610394.imop)
	c:RegisterEffect(e2)
end
-- 过滤条件：表侧表示且卡名为「太阴之咒眼」（44133040）的卡。
function c7610394.filter(c)
	return c:IsFaceup() and c:IsCode(44133040)
end
-- ①效果的发动检查：检查自己怪兽区至少有1个空位且可以特殊召唤「咒眼之眷属衍生物」（恶魔族·暗·1星·攻/守400）。
function c7610394.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：自己怪兽区域至少有1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动前检查：自己是否可以特殊召唤「咒眼之眷属衍生物」（恶魔族·暗·1星·攻/守400）。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,7610395,0x129,TYPES_TOKEN_MONSTER,400,400,1,RACE_FIEND,ATTRIBUTE_DARK) end
	-- 设置操作信息：预计特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
	-- 设置操作信息：预计特殊召唤1只衍生物（CATEGORY_TOKEN）。
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
end
-- ①效果的处理：满足条件时特殊召唤1只衍生物；若空位大于1、不受青眼精灵龙限制且魔陷区有「太阴之咒眼」，可选择改为同时特殊召唤2只。
function c7610394.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区域当前的可用空位数量。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	local flag=false
	-- 处理时再次确认至少有1个空位且可以特殊召唤「咒眼之眷属衍生物」。
	if ft>0 and Duel.IsPlayerCanSpecialSummonMonster(tp,7610395,0x129,TYPES_TOKEN_MONSTER,400,400,1,RACE_FIEND,ATTRIBUTE_DARK) then
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		if ft>1 and not Duel.IsPlayerAffectedByEffect(tp,59822133)
			-- 检查自己魔法与陷阱区域是否存在表侧表示的「太阴之咒眼」。
			and Duel.IsExistingMatchingCard(c7610394.filter,tp,LOCATION_SZONE,0,1,nil)
			-- 询问玩家是否改为特殊召唤2只衍生物。
			and Duel.SelectYesNo(tp,aux.Stringid(7610394,2)) then  --"是否特殊召唤2只？"
			flag=true
		end
		-- 创建第1只「咒眼之眷属衍生物」（7610395）。
		local token=Duel.CreateToken(tp,7610395)
		-- 执行第1只衍生物的特殊召唤步骤（与后续同时特殊召唤配合）。
		Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP)
		if flag==true then
			-- 创建第2只「咒眼之眷属衍生物」（7610395）。
			local token=Duel.CreateToken(tp,7610395)
			-- 执行第2只衍生物的特殊召唤步骤。
			Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP)
		end
		-- 完成所有特殊召唤步骤，使特殊召唤同时生效。
		Duel.SpecialSummonComplete()
	end
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		-- 这张卡的发动后，直到回合结束时自己不是恶魔族怪兽不能特殊召唤。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e1:SetTargetRange(1,0)
		e1:SetTarget(c7610394.splimit)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 对玩家tp注册本回合剩余时间内的恶魔族特召限制效果。
		Duel.RegisterEffect(e1,tp)
	end
end
-- 特召限制过滤函数：禁止特殊召唤非恶魔族的怪兽。
function c7610394.splimit(e,c)
	return not c:IsRace(RACE_FIEND)
end
-- ②效果的处理：注册一个持续至回合结束时的玩家场地效果，使自己场上表侧表示的「咒眼」魔法·陷阱卡不会成为对方的效果对象。
function c7610394.imop(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合，自己场上的「咒眼」魔法·陷阱卡不会成为对方的效果的对象。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	-- 设置效果代码为不能成为效果对象（EFFECT_CANNOT_BE_EFFECT_TARGET）。[脚本隐患/YGO317] 此效果通过Duel.RegisterEffect施加给场上「咒眼」魔陷，缺少EFFECT_FLAG_IGNORE_IMMUNE；在ocgcore的filter_effect免疫检查中，若受保护的卡处于不受其他卡效果影响的全抗状态，该取对象抗性将无法正常适用，建议补充e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)。
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e1:SetTargetRange(LOCATION_ONFIELD,0)
	e1:SetTarget(c7610394.imlimit)
	-- 设置适用值函数为aux.tgoval，仅禁止成为对方的效果对象。
	e1:SetValue(aux.tgoval)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 对玩家tp注册本回合内生效的取对象抗性效果。
	Duel.RegisterEffect(e1,tp)
end
-- 抗性适用过滤：自己场上表侧表示的「咒眼」（0x129）魔法·陷阱卡。
function c7610394.imlimit(e,c)
	return c:IsFaceup() and c:IsSetCard(0x129) and c:IsType(TYPE_SPELL+TYPE_TRAP)
end
