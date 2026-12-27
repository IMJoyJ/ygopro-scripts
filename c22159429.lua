--トリックスター・マジカローラ
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：以自己墓地1只「淘气仙星」怪兽为对象才能把这张卡发动。那只怪兽特殊召唤，把这张卡装备。这张卡从场上离开时那只怪兽破坏。
-- ②：1回合1次，装备怪兽用战斗·效果给与对方伤害的场合才能发动。从手卡把1只「淘气仙星」怪兽特殊召唤。
function c22159429.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：以自己墓地1只「淘气仙星」怪兽为对象才能把这张卡发动。那只怪兽特殊召唤，把这张卡装备。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,22159429+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c22159429.target)
	e1:SetOperation(c22159429.operation)
	c:RegisterEffect(e1)
	-- （内部辅助）在卡片离场前记录其效果是否已被无效
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EVENT_LEAVE_FIELD_P)
	e2:SetOperation(c22159429.checkop)
	c:RegisterEffect(e2)
	-- 这张卡从场上离开时那只怪兽破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetOperation(c22159429.desop)
	e3:SetLabelObject(e2)
	c:RegisterEffect(e3)
	-- ②：1回合1次，装备怪兽用战斗·效果给与对方伤害的场合才能发动。从手卡把1只「淘气仙星」怪兽特殊召唤。【缺陷提示】e4 缺少 EFFECT_FLAG_DAMAGE_CAL，伤害计算阶段（PHASE_DAMAGE_CAL）产生伤害时无法发动。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(22159429,0))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_DAMAGE)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCountLimit(1)
	-- 【真实脚本缺陷 / YGO320】监听 EVENT_DAMAGE 的场地诱发选发效果 e4 设置了 EFFECT_FLAG_DAMAGE_STEP 但缺少 EFFECT_FLAG_DAMAGE_CAL。依据 ocgcore/effect.cpp:317，EVENT_DAMAGE（1111）不在 1134~1136 例外范围内，在 PHASE_DAMAGE_CAL 产生伤害时若无 EFFECT_FLAG_DAMAGE_CAL 会直接返回 FALSE 导致无法发动，应改为 EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL。
	e4:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e4:SetCondition(c22159429.spcon)
	e4:SetTarget(c22159429.sptg)
	e4:SetOperation(c22159429.spop)
	c:RegisterEffect(e4)
end
-- 特殊召唤对象过滤函数：筛选能被自己特殊召唤的「淘气仙星」怪兽
function c22159429.spfilter(c,e,tp)
	return c:IsSetCard(0xfb) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的对象检查与发动检查：确认自己怪兽区有空位且墓地存在可特殊召唤的「淘气仙星」怪兽
function c22159429.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c22159429.spfilter(chkc,e,tp) end
	-- 检查自己怪兽区是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只可作为对象并特殊召唤的「淘气仙星」怪兽
		and Duel.IsExistingTarget(c22159429.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向自己发送选择特殊召唤对象怪兽的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己在墓地选择1只「淘气仙星」怪兽作为本连锁的对象
	local g=Duel.SelectTarget(tp,c22159429.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置当前连锁的操作信息：特殊召唤所选对象怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
	-- 设置当前连锁的操作信息：将这张卡本身作为装备卡装备
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- ①效果处理：若这张卡与对象怪兽仍关联，则特殊召唤对象怪兽并把这张卡装备给它，同时注册装备限制
function c22159429.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本连锁选择的墓地对象怪兽
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e)
		-- 分解特殊召唤该怪兽（表侧表示，须配合 SpecialSummonComplete 使用），若成功则执行装备
		and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
		-- 将这张卡作为装备卡装备给特殊召唤出来的怪兽
		Duel.Equip(tp,c,tc)
		-- 设置这张卡的装备对象限制：只能装备给本次特殊召唤的那只怪兽（e:GetOwner()）
		local e1=Effect.CreateEffect(tc)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(c22159429.eqlimit)
		c:RegisterEffect(e1)
	end
	-- 完成分解特殊召唤流程并触发相关时点
	Duel.SpecialSummonComplete()
end
-- 装备限制判定函数：仅允许装备给创建该限制效果的怪兽自身
function c22159429.eqlimit(e,c)
	return e:GetOwner()==c
end
-- 离场前检查函数：若这张卡离场前效果处于被无效状态则将 Label 设为 1，否则设为 0
function c22159429.checkop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsDisabled() then
		e:SetLabel(1)
	else e:SetLabel(0) end
end
-- 离场后破坏处理：若离场前未被无效，且原本装备的怪兽仍在怪兽区，则将其破坏
function c22159429.desop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabelObject():GetLabel()~=0 then return end
	local tc=e:GetHandler():GetFirstCardTarget()
	if tc and tc:IsLocation(LOCATION_MZONE) then
		-- 以效果原因破坏原本装备的那只怪兽
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
-- ②效果发动条件：对方受到伤害，且造成该伤害的战斗怪兽或效果来源卡是这张卡的装备怪兽
function c22159429.spcon(e,tp,eg,ep,ev,re,r,rp)
	local cet=e:GetHandler():GetEquipTarget()
	return ep~=tp and ((eg and eg:GetFirst() == cet) or (re and re:GetHandler() == cet))
end
-- 手卡特殊召唤过滤函数：筛选能被自己特殊召唤的「淘气仙星」怪兽
function c22159429.spfilter2(c,e,tp)
	return c:IsSetCard(0xfb) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果发动检查：确认自己怪兽区有空位且手卡存在可特殊召唤的「淘气仙星」怪兽
function c22159429.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡是否存在至少1只可特殊召唤的「淘气仙星」怪兽
		and Duel.IsExistingMatchingCard(c22159429.spfilter2,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 设置当前连锁的操作信息：从自己手卡特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- ②效果处理：若自己怪兽区仍有空位，则从手卡选1只「淘气仙星」怪兽表侧表示特殊召唤
function c22159429.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己怪兽区已无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择要特殊召唤的怪兽的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己在手卡选择1只可特殊召唤的「淘气仙星」怪兽
	local g=Duel.SelectMatchingCard(tp,c22159429.spfilter2,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
