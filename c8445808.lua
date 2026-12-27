--恋する乙女
-- 效果：
-- ①：只要这张卡在怪兽区域存在，可以攻击的对方怪兽必须向这张卡作出攻击。
-- ②：这张卡不会被战斗破坏。
-- ③：这张卡和对方怪兽进行战斗的伤害步骤结束时，可以从以下效果选择1个发动。
-- ●给对方场上1只表侧表示怪兽放置1个少女指示物。
-- ●得到有少女指示物放置的1只对方怪兽的控制权。
local s,id,o=GetID()
-- 初始化卡片效果：注册强制攻击效果 e1/e2、不会被战破效果 e3 及战斗后二选一诱发效果 e4
function s.initial_effect(c)
	-- 【效果】①：只要这张卡在怪兽区域存在，可以攻击的对方怪兽必须向这张卡作出攻击（e1 强制对方怪兽攻击，克隆出的 e2 结合 s.atklimit 将攻击目标限定为这张卡）。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_MUST_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(0,LOCATION_MZONE)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_MUST_ATTACK_MONSTER)
	e2:SetValue(s.atklimit)
	c:RegisterEffect(e2)
	-- 【效果】②：这张卡不会被战斗破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e3:SetValue(1)
	c:RegisterEffect(e3)
	-- 【效果】③：这张卡和对方怪兽进行战斗的伤害步骤结束时，可以从以下效果选择1个发动。●给对方场上1只表侧表示怪兽放置1个少女指示物。●得到有少女指示物放置的1只对方怪兽的控制权。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))  --"发动"
	e4:SetCategory(CATEGORY_CONTROL+CATEGORY_COUNTER)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_DAMAGE_STEP_END)
	e4:SetCondition(s.cccon)
	e4:SetTarget(s.cctg)
	e4:SetOperation(s.ccop)
	c:RegisterEffect(e4)
end
s.counter_add_list={0x1072}
s.mentioned_counter={
	[0x1072]=true,
}
-- 攻击对象限制值函数 s.atklimit：仅当目标怪兽 c 就是这张卡自身时返回 true，使对方怪兽只能攻击这张卡
function s.atklimit(e,c)
	return c==e:GetHandler()
end
-- ③效果发动条件函数 s.cccon：检查这张卡是否与本次战斗关联且确实是与对方怪兽进行了战斗
function s.cccon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsRelateToBattle() and c:IsStatus(STATUS_OPPO_BATTLE)
end
-- 控制权转移候选过滤函数 s.cfilter：检查怪兽控制权是否可以改变且上面放置有至少1个少女指示物（0x1072）
function s.cfilter(c)
	return c:IsControlerCanBeChanged() and c:GetCounter(0x1072)>0
end
-- ③效果对象/发动检查函数 s.cctg：分别检查能否放置指示物与能否夺取控制权，让玩家选择可执行选项并记录到 Label，同时动态更新效果 Category 与操作信息
function s.cctg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方怪兽区域是否存在至少1只可以放置1个少女指示物（0x1072）的怪兽（Card.IsCanAddCounter 内部要求表侧表示）
	local b1=Duel.IsExistingMatchingCard(Card.IsCanAddCounter,tp,0,LOCATION_MZONE,1,nil,0x1072,1)
	-- 检查对方怪兽区域是否存在至少1只满足 s.cfilter 条件（可变更控制权且放有少女指示物）的怪兽
	local b2=Duel.IsExistingMatchingCard(s.cfilter,tp,0,LOCATION_MZONE,1,nil)
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 or b2 then
		-- 通过 aux.SelectFromOptions 让玩家在“放置指示物”与“得到控制权”两个可用选项中选择1个
		op=aux.SelectFromOptions(tp,
			{b1,aux.Stringid(id,3),1},  --"放置指示物"
			{b2,aux.Stringid(id,4),2})  --"得到控制权"
	end
	e:SetLabel(op)
	if op==1 then
		e:SetCategory(CATEGORY_COUNTER)
		-- 获取对方怪兽区域所有可以放置1个少女指示物的怪兽组，用于设置操作信息
		local g=Duel.GetMatchingGroup(Card.IsCanAddCounter,tp,0,LOCATION_MZONE,nil,0x1072,1)
		-- 设置操作信息：预计对上述候选中的1只怪兽放置少女指示物
		Duel.SetOperationInfo(0,CATEGORY_COUNTER,g,1,0,0)
	elseif op==2 then
		e:SetCategory(CATEGORY_CONTROL)
		-- 获取对方怪兽区域所有满足 s.cfilter 条件的怪兽组，用于设置操作信息
		local g=Duel.GetMatchingGroup(s.cfilter,tp,0,LOCATION_MZONE,nil)
		-- 设置操作信息：预计得到上述候选中的1只怪兽的控制权
		Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,1,0,0)
	end
end
-- ③效果处理函数 s.ccop：根据发动时记录的 Label 分支，给选中的对方怪兽放置1个少女指示物或得到其控制权
function s.ccop(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if e:GetLabel()==1 then
		-- 向玩家发出选择提示：请选择要放置指示物的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_COUNTER)  --"请选择要放置指示物的卡"
		-- 从对方怪兽区域选择1只可以放置1个少女指示物的表侧表示怪兽
		local g=Duel.SelectMatchingCard(tp,Card.IsCanAddCounter,tp,0,LOCATION_MZONE,1,1,nil,0x1072,1)
		local tc=g:GetFirst()
		if tc then
			-- 播放选中该怪兽的提示动画
			Duel.HintSelection(g)
			tc:AddCounter(0x1072,1)
		end
	else
		-- 向玩家发出选择提示：请选择要改变控制权的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
		-- 从对方怪兽区域选择1只放有少女指示物且可变更控制权的怪兽
		local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,0,LOCATION_MZONE,1,1,nil)
		local tc=g:GetFirst()
		if tc then
			-- 播放选中该怪兽的提示动画
			Duel.HintSelection(g)
			-- 得到所选对方怪兽的控制权（转移至自己场上）
			Duel.GetControl(tc,tp)
		end
	end
end
