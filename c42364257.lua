--避雷針
-- 效果：
-- 对方使用了「雷击」的时候，破坏对方全部怪兽代替自己的怪兽。发动后这张卡破坏。
function c42364257.initial_effect(c)
	-- 对方使用了「雷击」的时候，破坏对方全部怪兽代替自己的怪兽。发动后这张卡破坏。（注：【脚本缺陷 YGO402】效果 e1 的 SetCategory 仅设置了 CATEGORY_DISABLE，漏写了 CATEGORY_DESTROY，尽管 target 与 activate 均包含破坏对方全部怪兽的处理。）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCondition(c42364257.condition)
	e1:SetTarget(c42364257.target)
	e1:SetOperation(c42364257.activate)
	c:RegisterEffect(e1)
end
-- 发动条件函数：判断对方发动的魔法·陷阱卡片效果是否为「雷击」（12580477）且该连锁效果可以被无效
function c42364257.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查发动者为对方、效果类型为卡片发动（EFFECT_TYPE_ACTIVATE）、卡名为「雷击」且该连锁可被无效
	return rp==1-tp and re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:GetHandler():IsCode(12580477) and Duel.IsChainDisablable(ev)
end
-- 发动检测与信息登记函数：检查对方怪兽区是否有怪兽，并登记无效与破坏操作信息
function c42364257.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取对方怪兽区的全部怪兽
	local g=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
	if chk==0 then return g:GetCount()>0 end
	-- 登记效果处理信息：将发动的「雷击」效果无效
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	-- 登记效果处理信息：将对方场上的全部怪兽破坏
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- 效果处理函数：无效对方的「雷击」效果后，破坏对方场上的全部怪兽
function c42364257.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 使对方发动的「雷击」连锁效果无效，若无效成功则继续处理
	if Duel.NegateEffect(ev) then
		-- 重新获取对方怪兽区的全部怪兽
		local g=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
		-- 【脚本缺陷 YGO402】发动型效果 e1 在处理时执行 Duel.Destroy(g,REASON_EFFECT) 破坏对方全部怪兽，但 initial_effect 中 SetCategory 仅设置了 CATEGORY_DISABLE 而未包含 CATEGORY_DESTROY。缺少 CATEGORY_DESTROY 会导致依赖 SetCategory 判定破坏效果的响应/检索（如星尘龙等）无法正确识别。应改为 e1:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)。
		Duel.Destroy(g,REASON_EFFECT)
	end
end
