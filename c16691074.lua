--オッドアイズ・アブソリュート・ドラゴン
-- 效果：
-- 7星怪兽×2
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己或对方的怪兽的攻击宣言时，把这张卡1个超量素材取除才能发动。那次攻击无效。那之后，可以从自己的手卡·墓地把1只「异色眼」怪兽特殊召唤。
-- ②：超量召唤的这张卡被送去墓地的场合才能发动。从额外卡组把「异色眼绝零龙」以外的1只「异色眼」怪兽特殊召唤。
function c16691074.initial_effect(c)
	-- 添加超量召唤手续：需要7星怪兽×2作为超量素材
	aux.AddXyzProcedure(c,nil,7,2)
	c:EnableReviveLimit()
	-- ①：自己或对方的怪兽的攻击宣言时，把这张卡1个超量素材取除才能发动。那次攻击无效。那之后，可以从自己的手卡·墓地把1只「异色眼」怪兽特殊召唤。[脚本缺陷 YGO265] 官方FAQ fid=23215明确点名本效果包含从墓地特殊召唤怪兽，但脚本缺少CATEGORY_GRAVE_SPSUMMON且未设置SetTarget标注LOCATION_GRAVE，会导致《屋敷童》等无法连锁
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(16691074,0))  --"攻击无效"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetCountLimit(1,16691074)
	e1:SetCost(c16691074.atkcost)
	e1:SetOperation(c16691074.atkop)
	c:RegisterEffect(e1)
	-- ②：超量召唤的这张卡被送去墓地的场合才能发动。从额外卡组把「异色眼绝零龙」以外的1只「异色眼」怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(16691074,1))  --"从额外卡组特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,16691075)
	e2:SetCondition(c16691074.spcon)
	e2:SetTarget(c16691074.sptg)
	e2:SetOperation(c16691074.spop)
	c:RegisterEffect(e2)
end
-- ①效果发动代价函数：检查并取除这张卡自身的1个超量素材作为发动cost
function c16691074.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ①效果特殊召唤过滤函数：筛选「异色眼」(0x99)字段且可以被此效果特殊召唤的怪兽
function c16691074.spfilter1(c,e,tp)
	return c:IsSetCard(0x99) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果处理函数：无效本次攻击后，若怪兽区有空位且手卡·墓地存在可特招的「异色眼」怪兽，可选择特殊召唤其中1只
function c16691074.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 无效当前的攻击宣言，并确认攻击确实被成功无效
	if Duel.NegateAttack() then
		-- 检查自己主要怪兽区是否有空位，若无则结束后续特殊召唤处理
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		-- 从自己的手卡与墓地中获取受王家长眠之谷限制保护后仍满足spfilter1条件的「异色眼」怪兽卡片组
		local g1=Duel.GetMatchingGroup(aux.NecroValleyFilter(c16691074.spfilter1),tp,LOCATION_HAND+LOCATION_GRAVE,0,nil,e,tp)
		-- 若存在可特殊召唤的怪兽，询问玩家是否要继续进行特殊召唤
		if g1:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(16691074,2)) then  --"是否要特殊召唤？"
			-- 中断当前效果处理（使攻击无效与后续特殊召唤视为不同时处理）
			Duel.BreakEffect()
			-- 向玩家发送“请选择要特殊召唤的卡”的选择提示信息
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local g2=g1:Select(tp,1,1,nil)
			-- 将选出的「异色眼」怪兽表侧表示特殊召唤到自己场上。[真实脚本缺陷 YGO265] 官方FAQ fid=23215已明确将「异色眼绝零龙」①效果列为“包含从墓地特殊召唤怪兽的效果”，无论发动时墓地是否有「异色眼」怪兽均可被《屋敷童》连锁；但e1:SetCategory仅写了CATEGORY_SPECIAL_SUMMON而漏写CATEGORY_GRAVE_SPSUMMON，且e1缺少SetTarget函数调用Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)，会导致《屋敷童》《闭锁世界的冥神》等无法正常连锁
			Duel.SpecialSummon(g2,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- ②效果发动条件函数：检查这张卡送去墓地前是否位于怪兽区且是通过超量召唤出场的
function c16691074.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsSummonType(SUMMON_TYPE_XYZ)
end
-- ②效果特殊召唤过滤函数：筛选额外卡组中「异色眼绝零龙」以外的「异色眼」(0x99)怪兽，且满足特殊召唤条件与额外怪兽区/连接端空格要求
function c16691074.spfilter2(c,e,tp)
	return c:IsSetCard(0x99) and not c:IsCode(16691074)
		-- 检查卡片是否可被特殊召唤以及自己场上是否存在可供该额外卡组怪兽出场的空格
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- ②效果目标函数：发动时检查额外卡组是否存在满足条件的「异色眼」怪兽，并设置从额外卡组特殊召唤的操作信息
function c16691074.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检测额外卡组是否存在至少1只满足spfilter2条件的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c16691074.spfilter2,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 声明本次效果包含从自己额外卡组特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ②效果处理函数：从额外卡组选择1只满足条件的「异色眼」怪兽并表侧表示特殊召唤到自己场上
function c16691074.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送“请选择要特殊召唤的卡”的选择提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从额外卡组中选择1只满足spfilter2条件的「异色眼」怪兽
	local g=Duel.SelectMatchingCard(tp,c16691074.spfilter2,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选出的怪兽表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
