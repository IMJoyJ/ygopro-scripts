--DDD反骨王レオニダス
-- 效果：
-- ←3 【灵摆】 3→
-- ①：自己受到效果伤害时才能把这个效果发动。这张卡破坏，并且这个回合，给与基本分伤害的效果再变成让基本分回复的效果。
-- 【怪兽效果】
-- ①：自己受到效果伤害时才能发动。这张卡从手卡特殊召唤，自己基本分回复受到的伤害的数值。
-- ②：只要这张卡在怪兽区域存在，自己受到的效果伤害变成0。
function c92536468.initial_effect(c)
	-- 为这张卡注册灵摆怪兽通用属性（灵摆卡的发动与灵摆召唤）
	aux.EnablePendulumAttribute(c)
	-- ①：自己受到效果伤害时才能把这个效果发动。这张卡破坏，并且这个回合，给与基本分伤害的效果再变成让基本分回复的效果。（注：e2注册时漏写SetCategory(CATEGORY_DESTROY)）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(92536468,0))  --"这张卡破坏"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCode(EVENT_DAMAGE)
	e2:SetCondition(c92536468.effcon)
	e2:SetTarget(c92536468.revtg)
	e2:SetOperation(c92536468.revop)
	c:RegisterEffect(e2)
	-- ①：自己受到效果伤害时才能发动。这张卡从手卡特殊召唤，自己基本分回复受到的伤害的数值。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(92536468,1))  --"这张卡从手卡特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_RECOVER)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetRange(LOCATION_HAND)
	e3:SetCode(EVENT_DAMAGE)
	e3:SetCondition(c92536468.effcon)
	e3:SetTarget(c92536468.sptg)
	e3:SetOperation(c92536468.spop)
	c:RegisterEffect(e3)
	-- ②：只要这张卡在怪兽区域存在，自己受到的效果伤害变成0。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetCode(EFFECT_CHANGE_DAMAGE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetTargetRange(1,0)
	e4:SetValue(c92536468.damval)
	c:RegisterEffect(e4)
	local e5=e4:Clone()
	e5:SetCode(EFFECT_NO_EFFECT_DAMAGE)
	c:RegisterEffect(e5)
end
-- 定义e2与e3共用的触发条件函数：受到伤害的玩家是自己，且伤害原因为效果伤害
function c92536468.effcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==tp and bit.band(r,REASON_EFFECT)~=0
end
-- 定义灵摆效果e2的发动目标函数：始终可发动并声明破坏这张卡的操作信息
function c92536468.revtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁包含破坏这张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
end
-- 定义灵摆效果e2的效果处理函数：破坏这张卡，若成功破坏则注册这个回合效果伤害变回复的全局效果
function c92536468.revop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- [缺陷 YGO402] 检查这张卡仍与效果有联系并将其破坏，但e2注册时漏写了e2:SetCategory(CATEGORY_DESTROY)，虽在revtg设置了SetOperationInfo，依赖Effect.IsHasCategory(CATEGORY_DESTROY)的检查或提示无法识别e2是破坏效果；应在e2初始化时补上。
	if c:IsRelateToEffect(e) and Duel.Destroy(c,REASON_EFFECT)~=0 then
		-- 并且这个回合，给与基本分伤害的效果再变成让基本分回复的效果。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_REVERSE_DAMAGE)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetTargetRange(1,1)
		e1:SetValue(c92536468.revval)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 向发动玩家tp注册持续到回合结束的全局效果e1（效果伤害变成回复）
		Duel.RegisterEffect(e1,tp)
	end
end
-- 定义伤害反转判定值函数：若为效果伤害（REASON_EFFECT）则返回true使其变为回复
function c92536468.revval(e,re,r,rp,rc)
	return bit.band(r,REASON_EFFECT)~=0
end
-- 定义怪兽效果e3的发动目标函数：检查自己怪兽区有空位且这张卡可特殊召唤
function c92536468.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区域是否有可用的空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置当前连锁包含特殊召唤这张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	-- 设置当前连锁包含使自己回复ev点基本分的操作信息
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,ev)
end
-- 定义怪兽效果e3的效果处理函数：将这张卡特殊召唤，成功后回复与受到的伤害相同数值的基本分
function c92536468.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查这张卡仍与效果有联系且从手卡表侧特殊召唤成功
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 使自己基本分回复刚才受到的伤害数值ev
		Duel.Recover(tp,ev,REASON_EFFECT)
	end
end
-- 定义怪兽效果e4的伤害数值变更函数：若为效果伤害则将伤害数值改为0，否则保持原数值val
function c92536468.damval(e,re,val,r,rp,rc)
	if bit.band(r,REASON_EFFECT)~=0 then return 0 end
	return val
end
