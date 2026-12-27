--ゴーストリック・ショット
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从自己的手卡·墓地选1只「鬼计」怪兽特殊召唤。那之后，可以选自己场上1只里侧表示的「鬼计」怪兽变成表侧攻击表示。
-- ②：把墓地的这张卡除外，以自己场上1只「鬼计」超量怪兽为对象才能发动。从自己墓地选1张「鬼计」卡在作为对象的怪兽下面重叠作为超量素材。
function c69809989.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：从自己的手卡·墓地选1只「鬼计」怪兽特殊召唤。那之后，可以选自己场上1只里侧表示的「鬼计」怪兽变成表侧攻击表示。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(69809989,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_POSITION)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,69809989)
	e1:SetTarget(c69809989.sptg)
	e1:SetOperation(c69809989.spop)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外，以自己场上1只「鬼计」超量怪兽为对象才能发动。从自己墓地选1张「鬼计」卡在作为对象的怪兽下面重叠作为超量素材。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(69809989,1))  --"补充超量素材"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,69809990)
	-- 设置发动代价为 aux.bfgcost：发动时将墓地里的这张卡除外作为 cost
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c69809989.mattg)
	e2:SetOperation(c69809989.matop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选属于「鬼计」字段（0x8d）且可以被本效果特殊召唤的怪兽
function c69809989.spfilter(c,e,tp)
	return c:IsSetCard(0x8d) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的发动检查函数（前半）：检查自己怪兽区有空位且手卡或墓地存在可特殊召唤的「鬼计」怪兽
function c69809989.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查（chk==0）：确认自己怪兽区可用空格数大于0
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认自己手卡或墓地（LOCATION_HAND+LOCATION_GRAVE）存在至少1只满足 spfilter 的「鬼计」怪兽
		and Duel.IsExistingMatchingCard(c69809989.spfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 登记操作信息：预计从自己手卡或墓地特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end
-- 过滤函数：筛选属于「鬼计」字段（0x8d）、处于里侧表示且可以通过效果改变表示形式的怪兽
function c69809989.cfilter(c)
	return c:IsSetCard(0x8d) and c:IsFacedown() and c:IsCanChangePosition()
end
-- ①效果的处理函数：从手卡·墓地选1只「鬼计」怪兽特殊召唤，成功后若自己场上有满足条件的里侧「鬼计」怪兽则可选择其中1只变成表侧攻击表示
function c69809989.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时再次检查自己怪兽区是否仍有空位，若无空位则直接结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己玩家发送选择提示：「请选择要特殊召唤的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡或墓地选择1只满足 spfilter 且不受王家长眠之谷限制（NecroValleyFilter）的「鬼计」怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c69809989.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 确认选中了怪兽并成功将其表侧表示特殊召唤到自己场上（返回成功数量>0）
	if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0
		-- 检查自己怪兽区是否存在满足 cfilter 的里侧表示「鬼计」怪兽
		and Duel.IsExistingMatchingCard(c69809989.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 询问玩家 tp 是否选择将场上1只里侧表示的「鬼计」怪兽变成表侧攻击表示
		and Duel.SelectYesNo(tp,aux.Stringid(69809989,2)) then  --"是否选怪兽变成表侧攻击表示？"
		-- 中断当前效果处理（BreakEffect），使后续改变表示形式与前面的特殊召唤视为不同时处理
		Duel.BreakEffect()
		-- 向自己玩家发送选择提示：「请选择要改变表示形式的怪兽」
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
		-- 从自己怪兽区选择1只满足 cfilter 的里侧表示「鬼计」怪兽
		local sg=Duel.SelectMatchingCard(tp,c69809989.cfilter,tp,LOCATION_MZONE,0,1,1,nil)
		-- 将选中的里侧表示「鬼计」怪兽变成表侧攻击表示（POS_FACEUP_ATTACK）
		Duel.ChangePosition(sg,POS_FACEUP_ATTACK)
	end
end
-- 过滤函数：筛选表侧表示且属于「鬼计」字段（0x8d）的超量怪兽
function c69809989.xyzfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:IsSetCard(0x8d)
end
-- 过滤函数：筛选属于「鬼计」字段（0x8d）且可以成为超量素材（IsCanOverlay）的卡
function c69809989.mfilter(c)
	return c:IsSetCard(0x8d) and c:IsCanOverlay()
end
-- ②效果的发动目标与对象检查：检查对象转移时的合法性，并确认自己场上有「鬼计」超量怪兽且墓地有除自身外可作为超量素材的「鬼计」卡
function c69809989.mattg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- [严重真实缺陷/YGO101+YGO304] 此处将 chkc:IsLocation(LOCATION_MZONE) 误写成了 chkc:IsPosition(LOCATION_MZONE)！经核查 ocgcore（common.h:56,76），LOCATION_MZONE(0x04) 与 POS_FACEUP_DEFENSE(0x04) 数值相同，导致两个实际错误：(1) 错误地只允许将对象转移到表侧守备表示的怪兽，表侧攻击表示的「鬼计」超量怪兽会被非法拒绝；(2) 完全缺失怪兽区位置校验，与同函数 Duel.IsExistingTarget 限定区域（LOCATION_MZONE）不一致。应修正为 chkc:IsLocation(LOCATION_MZONE)。
	if chkc then return chkc:IsControler(tp) and chkc:IsPosition(LOCATION_MZONE) and c69809989.xyzfilter(chkc) end
	-- 发动可行性检查（chk==0）：确认自己怪兽区存在至少1只满足 xyzfilter 且可成为对象的「鬼计」超量怪兽
	if chk==0 then return Duel.IsExistingTarget(c69809989.xyzfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 确认自己墓地存在除这张卡自身以外的至少1张满足 mfilter 的「鬼计」卡
		and Duel.IsExistingMatchingCard(c69809989.mfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler()) end
	-- 向自己玩家发送选择提示：「请选择表侧表示的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 选择自己怪兽区1只满足 xyzfilter 的「鬼计」超量怪兽作为本次连锁的对象
	Duel.SelectTarget(tp,c69809989.xyzfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ②效果的处理函数：确认对象超量怪兽仍与效果有联系且不受本效果免疫时，从自己墓地选择1张不受王谷影响的「鬼计」卡作为其超量素材
function c69809989.matop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁的对象怪兽 tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and not tc:IsImmuneToEffect(e) then
		-- 向自己玩家发送选择提示：「请选择要作为超量素材的卡」
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
		-- 从自己墓地选择1张满足 mfilter 且不受王家长眠之谷限制（NecroValleyFilter）的「鬼计」卡
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c69809989.mfilter),tp,LOCATION_GRAVE,0,1,1,nil)
		if g:GetCount()>0 then
			-- 将选中的墓地卡组 g 叠放到对象超量怪兽 tc 下面作为超量素材
			Duel.Overlay(tc,g)
		end
	end
end
