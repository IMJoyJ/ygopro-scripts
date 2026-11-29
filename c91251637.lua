--盟約のジャベリンビートル
local s,id,o=GetID()
-- 定义盟约的标枪独角仙的初始化函数，添加卡名记述与苏生限制，并注册手卡二速仪式召唤效果及仪式召唤成功时的同纵列破坏加攻效果
function s.initial_effect(c)
	-- 在这张卡的效果记述列表中添加自身卡号
	aux.AddCodeList(c,id)
	c:EnableReviveLimit()
	-- 调用aux.AddRitualProcGreater2创建等级可溢出的手卡昆虫族仪式召唤效果（暂不注册以便修改属性）
	local e1=aux.AddRitualProcGreater2(c,s.ritfilter,LOCATION_HAND,nil,nil,true)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_DUEL)
	e1:SetCondition(s.rspcon)
	e1:SetCost(s.rspcost)
	c:RegisterEffect(e1)
	-- ②：这张卡仪式召唤成功的场合，以与这张卡相同纵列的场上1张其他卡为对象才能发动。那张卡破坏，这张卡的攻击力上升600。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e2:SetCondition(s.descon)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
end
-- 仪式怪兽过滤函数：筛选昆虫族怪兽
function s.ritfilter(c)
	return c:IsRace(RACE_INSECT)
end
-- 手卡仪式召唤效果e1的发动条件函数：判断当前是否处于主要阶段
function s.rspcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前阶段是否为双方的主要阶段
	return Duel.IsMainPhase()
end
-- 手卡仪式召唤效果e1的代价函数：发动前检查手卡中的这张卡是否未处于公开状态
function s.rspcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsPublic() end
end
-- 破坏效果e2的发动条件函数：检查这张卡是否是通过仪式召唤特殊召唤成功的
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL)
end
-- 同纵列卡片过滤函数：判断卡片c是否包含在指定的纵列卡片组g中
function s.filter(c,g)
	return g:IsContains(c)
end
-- 破坏效果e2的目标函数：获取自身所在纵列的卡片组，检查并选择场上除自身外同纵列的1张卡作为对象并设置破坏信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	local cg=c:GetColumnGroup()
	if chkc then return s.filter(chkc,cg) and chkc:IsOnField() and chkc~=c end
	-- 发动前检查场上是否存在除自身以外、与自身同纵列的可取对象卡片
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,c,cg) end
	-- 发送选择要破坏卡片的提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家选择场上除自身外同纵列的1张卡作为取对象目标
	local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,c,cg)
	-- 设置当前连锁的操作信息：声明将破坏所选的对象卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 破坏效果e2的效果处理函数：破坏对象卡，若破坏成功且自身仍在场表侧表示，则注册使自身攻击力上升600的效果
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取效果发动时指定的第一个对象卡
	local tc=Duel.GetFirstTarget()
	-- 判断对象卡是否仍与连锁相关且在场上，并执行效果破坏，确认实际破坏数量不为0
	if tc:IsRelateToChain() and tc:IsOnField() and Duel.Destroy(tc,REASON_EFFECT)~=0
		and c:IsFaceup() and c:IsRelateToChain() then
		-- 这张卡的攻击力上升600。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(600)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	end
end
