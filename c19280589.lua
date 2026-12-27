--小天使テルス
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡从怪兽区域送去墓地的场合才能发动。在自己场上把1只「忒勒斯的羽翼衍生物」（天使族·光·1星·攻/守0）特殊召唤。
-- ②：自己场上有「忒勒斯的羽翼衍生物」存在的场合，把墓地的这张卡和手卡1张魔法卡除外才能发动。在自己场上把2只「忒勒斯的羽翼衍生物」特殊召唤。这个效果的发动后，直到回合结束时自己不是从手卡中不能把怪兽特殊召唤。
function c19280589.initial_effect(c)
	-- ①：这张卡从怪兽区域送去墓地的场合才能发动。在自己场上把1只「忒勒斯的羽翼衍生物」（天使族·光·1星·攻/守0）特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(19280589,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetCountLimit(1,19280589)
	e1:SetCondition(c19280589.tkcon1)
	e1:SetTarget(c19280589.tktg1)
	e1:SetOperation(c19280589.tkop1)
	c:RegisterEffect(e1)
	-- ②：自己场上有「忒勒斯的羽翼衍生物」存在的场合，把墓地的这张卡和手卡1张魔法卡除外才能发动。在自己场上把2只「忒勒斯的羽翼衍生物」特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(19280589,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,19280590)
	e2:SetCost(c19280589.tkcost2)
	e2:SetCondition(c19280589.tkcon2)
	e2:SetTarget(c19280589.tktg2)
	e2:SetOperation(c19280589.tkop2)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件：检查这张卡送去墓地前是否位于怪兽区域。
function c19280589.tkcon1(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_MZONE)
end
-- ①效果的目标函数：检查怪兽区空位及能否特殊召唤「忒勒斯的羽翼衍生物」。
function c19280589.tktg1(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区域是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己是否可以将1只1星光属性天使族「忒勒斯的羽翼衍生物」（19280590，攻/守0）特殊召唤。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,19280590,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_FAIRY,ATTRIBUTE_LIGHT) end
	-- 登记包含1只衍生物生成的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 登记包含特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- ①效果的处理函数：若仍有怪兽区空位且允许特殊召唤该衍生物，则生成并表侧特殊召唤1只「忒勒斯的羽翼衍生物」。
function c19280589.tkop1(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己主要怪兽区域是否有空位，若无则结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 处理时再次检查自己是否能够特殊召唤该规格的衍生物。
	if Duel.IsPlayerCanSpecialSummonMonster(tp,19280590,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_FAIRY,ATTRIBUTE_LIGHT) then
		-- 在内存中创建1张「忒勒斯的羽翼衍生物」（19280590）。
		local token=Duel.CreateToken(tp,19280590)
		-- 将创建的衍生物以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 过滤函数：筛选可以作为代价除外的魔法卡。
function c19280589.tkcsfilter(c)
	return c:IsType(TYPE_SPELL) and c:IsAbleToRemoveAsCost()
end
-- ②效果的代价函数：将墓地的这张卡自身和手卡1张魔法卡一起表侧除外。
function c19280589.tkcost2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 代价检查：确认手卡存在至少1张可作为代价除外的魔法卡（排除自身），且墓地的自身也可作为代价除外。
	if chk==0 then return Duel.IsExistingMatchingCard(c19280589.tkcsfilter,tp,LOCATION_HAND,0,1,c) and c:IsAbleToRemoveAsCost() end
	-- 向自己玩家发送选择提示：“请选择要除外的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让自己在手卡选择1张可作为代价除外的魔法卡。
	local g=Duel.SelectMatchingCard(tp,c19280589.tkcsfilter,tp,LOCATION_HAND,0,1,1,c)
	g:AddCard(c)
	-- 将手卡所选魔法卡与墓地自身以表侧表示作为代价除外。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 过滤函数：筛选表侧表示的「忒勒斯的羽翼衍生物」（19280590）。
function c19280589.ctkfilter(c)
	return c:IsFaceup() and c:IsCode(19280590)
end
-- ②效果的发动条件：检查自己场上是否存在表侧表示的「忒勒斯的羽翼衍生物」。
function c19280589.tkcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 检测自己场上（LOCATION_ONFIELD）是否存在符合条件的衍生物。
	return Duel.IsExistingMatchingCard(c19280589.ctkfilter,tp,LOCATION_ONFIELD,0,1,nil)
end
-- ②效果的目标函数：检查是否受青眼精灵龙限制、怪兽区是否有2个以上空位及能否特召该衍生物。
function c19280589.tktg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己主要怪兽区域是否至少有2个空位。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		-- 检查自己是否可以将「忒勒斯的羽翼衍生物」特殊召唤。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,19280590,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_FAIRY,ATTRIBUTE_LIGHT) end
	-- 登记包含2只衍生物生成的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,2,0,0)
	-- 登记包含特殊召唤2只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,0,0)
end
-- ②效果的处理函数：满足空位与青眼精灵龙限制等条件时试图特殊召唤2只「忒勒斯的羽翼衍生物」，之后施加本回合仅能从手卡特殊召唤的誓约限制。
function c19280589.tkop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>1 and not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 处理时再次检查自己是否可以特殊召唤「忒勒斯的羽翼衍生物」。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,19280590,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_FAIRY,ATTRIBUTE_LIGHT) then
		for i=1,2 do
			-- 在循环中创建1张「忒勒斯的羽翼衍生物」（19280590）。
			local token=Duel.CreateToken(tp,19280590)
			-- [真实脚本缺陷/YGO377] 在 for i=1,2 循环内无 Duel.BreakEffect() 反复调用 Duel.SpecialSummon，会将卡文要求的同时特召2只衍生物拆成两次独立特召（引发增殖的 G 多抽、激流葬等时点异常）；应改用 Duel.SpecialSummonStep 并在循环后调用 Duel.SpecialSummonComplete()。
			Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)
		end
	end
	-- 这个效果的发动后，直到回合结束时自己不是从手卡中不能把怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c19280589.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将上述自肃限制效果注册到自己玩家身上，持续至回合结束。
	Duel.RegisterEffect(e1,tp)
end
-- 限制目标函数：阻止任何不来自手卡位置的怪兽特殊召唤。
function c19280589.splimit(e,c)
	return not c:IsLocation(LOCATION_HAND)
end
