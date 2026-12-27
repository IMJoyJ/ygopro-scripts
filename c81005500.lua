--お菓子の大精霊ウィーン
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤·特殊召唤的场合才能发动。这张卡在自己场上表侧表示存在的场合，对方从以下效果选1个，自己让那个效果适用。
-- ●这张卡的攻击力上升自己墓地的不死族怪兽数量×800。
-- ●给与对方为自己墓地的不死族怪兽数量×500伤害。
-- ②：这张卡被战斗·效果破坏的场合才能发动。从对方墓地把1只怪兽在自己场上特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：注册召唤·特殊召唤成功的①效果（e1/e2）与被战斗·效果破坏的②效果（e3），实现「这个卡名的①②的效果1回合各能使用1次。」的限制。
function s.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡召唤·特殊召唤的场合才能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"攻击力上升或者给予伤害"
	e1:SetCategory(CATEGORY_DAMAGE+CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.actg)
	e1:SetOperation(s.acop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- 这个卡名的②的效果1回合只能使用1次。②：这张卡被战斗·效果破坏的场合才能发动。从对方墓地把1只怪兽在自己场上特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"对方墓地怪兽在自己场上特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
-- 定义①效果的对象/发动条件检测函数：检查自己墓地是否至少有1只不死族怪兽。
function s.actg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前校验：自己墓地必须存在至少1只不死族怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsRace,tp,LOCATION_GRAVE,0,1,nil,RACE_ZOMBIE) end
end
-- 定义①效果的处理函数：确认自身仍在场表侧且控制者为自己后，统计自己墓地不死族怪兽数量，由对方在上升攻击力与给予伤害两项中选1项适用。
function s.acop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() or c:IsControler(1-tp) then return end
	-- 统计自己墓地中不死族怪兽的数量。
	local ct=Duel.GetMatchingGroupCount(Card.IsRace,tp,LOCATION_GRAVE,0,nil,RACE_ZOMBIE)
	if ct==0 then return end
	-- 让对方玩家（1-tp）在「攻击力上升」与「给与伤害」两个选项中选择1个（res为0或1）。
	local res=Duel.SelectOption(1-tp,aux.Stringid(id,2),aux.Stringid(id,3))  --"攻击力上升/伤害给与"
	if res==0 then
		-- 这张卡在自己场上表侧表示存在的场合，对方从以下效果选1个，自己让那个效果适用。●这张卡的攻击力上升自己墓地的不死族怪兽数量×800。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		-- 【真实缺陷/YGO401】这是怪兽自身发动并仅作用于自身的攻击力变化效果（owner==handler==c），SetReset仅写了RESET_EVENT+RESETS_STANDARD而缺少RESET_DISABLE；按官方OCG FAQ 18191及ocgcore/card.cpp(1749-1768)机制，缺少RESET_DISABLE会导致该卡受到无限泡影/效果遮蒙者等无效效果影响时攻守变化既不会停止适用也不会被重置，临时无效结束后仍保持上升（正确裁定应立即归零且不再回弹）。应改为RESET_EVENT+RESETS_STANDARD+RESET_DISABLE。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(ct*800)
		c:RegisterEffect(e1)
	elseif res==1 then
		-- 给与对方为自己墓地的不死族怪兽数量×500伤害。
		Duel.Damage(1-tp,ct*500,REASON_EFFECT)
	end
end
-- 定义②效果的发动条件函数：检查自身破坏原因是否包含效果破坏或战斗破坏。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return r&(REASON_EFFECT+REASON_BATTLE)~=0
end
-- 定义②效果的苏生过滤函数：检查目标卡能否被自己通过此效果特殊召唤（遵守苏生限制与召唤条件）。
function s.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义②效果的对象/操作信息函数：检查自己怪兽区是否有空位且对方墓地存在可特殊召唤的怪兽，并设置特殊召唤操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前校验：自己主要怪兽区至少有1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动前校验：对方墓地至少存在1只可被特殊召唤的怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,0,LOCATION_GRAVE,1,nil,e,tp) end
	-- 设置特殊召唤操作信息（注：此处存在轻微参数缺陷，第5参数target_player传入tp而非1-tp，但实际检测与特殊召唤目标均为对方墓地(0,LOCATION_GRAVE)，建议改为1-tp）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- 定义②效果的处理函数：再次确认自己怪兽区有空位后，从对方墓地选择1只不受王家长眠之谷影响的怪兽特殊召唤到自己场上。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时校验：若自己怪兽区已无空位则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择提示：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己在对方墓地选择1只不受王家长眠之谷影响且满足特殊召唤条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,0,LOCATION_GRAVE,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将所选对方墓地怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
