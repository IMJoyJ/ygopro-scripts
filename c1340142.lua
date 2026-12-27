--ヴァルモニカの神奏－ヴァーラル
-- 效果：
-- 包含「异响鸣」连接怪兽的怪兽2只
-- ①：只要自己场上有响鸣指示物6个以上存在，场上的这张卡不受「异响鸣」卡以外的卡的效果影响。
-- ②：这张卡在同1次的战斗阶段中在通常攻击外加上可以作出最多有自己场上的4星「异响鸣」怪兽数量的攻击。
-- ③：1回合1次，对方把怪兽特殊召唤之际才能发动。那次特殊召唤无效，那些怪兽破坏。那之后，自己场上3个响鸣指示物取除。
local s,id,o=GetID()
-- 注册卡片c1340142（异响鸣之神奏-星光天魔）的连接召唤手续、苏生限制及①②③三个效果
function s.initial_effect(c)
	-- 包含「异响鸣」连接怪兽的怪兽2只（指定连接素材数量为2且须满足lcheck）
	aux.AddLinkProcedure(c,nil,2,2,s.lcheck)
	c:EnableReviveLimit()
	-- ①：只要自己场上有响鸣指示物6个以上存在，场上的这张卡不受「异响鸣」卡以外的卡的效果影响。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(s.imcon)
	e1:SetValue(s.efilter)
	c:RegisterEffect(e1)
	-- ②：这张卡在同1次的战斗阶段中在通常攻击外加上可以作出最多有自己场上的4星「异响鸣」怪兽数量的攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EXTRA_ATTACK)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(s.atkval)
	c:RegisterEffect(e2)
	-- ③：1回合1次，对方把怪兽特殊召唤之际才能发动。那次特殊召唤无效，那些怪兽破坏。那之后，自己场上3个响鸣指示物取除。（注：e3:SetDescription的辅助注释误写为“多次攻击”，且s.disop漏写了Duel.Destroy）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"多次攻击"
	-- 设置e3的效果分类为无效召唤+破坏；【真实脚本缺陷 YGO402】虽然SetCategory正确声明了CATEGORY_DESTROY且卡文明写“那些怪兽破坏”，但s.disop仅调用了Duel.NegateSummon(eg)而漏掉了Duel.Destroy(eg,REASON_EFFECT)（s.distg也漏设了CATEGORY_DESTROY的SetOperationInfo）。ocgcore中NegateSummon只标记STATUS_SUMMON_DISABLED并不会破坏怪兽，导致实战中被无效的怪兽不会被破坏效果处理（无法触发破坏相关效果/代破）。应在distg补设CATEGORY_DESTROY操作信息并在disop补上Duel.Destroy(eg,REASON_EFFECT)
	e3:SetCategory(CATEGORY_DISABLE_SUMMON+CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EVENT_SPSUMMON)
	e3:SetCountLimit(1)
	e3:SetCondition(s.discon)
	e3:SetTarget(s.distg)
	e3:SetOperation(s.disop)
	c:RegisterEffect(e3)
end
s.mentioned_counter={
	[0x6a]=true,
}
-- 定义lfilter过滤器：筛选用作连接素材时为连接怪兽且属于「异响鸣」（0x1a3）字段的卡
function s.lfilter(c)
	return c:IsLinkType(TYPE_LINK) and c:IsLinkSetCard(0x1a3)
end
-- 定义lcheck连接素材组检查函数：要求素材组g中至少包含1只符合lfilter的「异响鸣」连接怪兽
function s.lcheck(g)
	return g:IsExists(s.lfilter,1,nil)
end
-- 定义cfilter过滤器：筛选场上存在至少1个响鸣指示物（0x6a）的卡
function s.cfilter(c)
	return c:GetCounter(0x6a)>0
end
-- 定义iee取值函数：返回卡片c上的响鸣指示物（0x6a）数量
function s.iee(c)
	return c:GetCounter(0x6a)
end
-- 定义imcon条件函数：统计自己场上所有卡片上的响鸣指示物总数，超过5个（即6个以上）时返回true
function s.imcon(e)
	-- 取得自己场上（LOCATION_ONFIELD）所有带有响鸣指示物的卡片组sg
	local sg=Duel.GetMatchingGroup(s.cfilter,e:GetHandler():GetControler(),LOCATION_ONFIELD,0,nil)
	local ct=sg:GetSum(s.iee)
	return ct>5
end
-- 定义efilter免疫过滤函数：当施加效果te的拥有者卡不属于「异响鸣」（0x1a3）字段时返回true，表示不受其影响
function s.efilter(e,te)
	return not te:GetOwner():IsSetCard(0x1a3)
end
-- 定义atkfilter过滤器：筛选等级为4、表侧表示且属于「异响鸣」（0x1a3）字段的怪兽
function s.atkfilter(c)
	return c:IsLevel(4) and c:IsFaceup() and c:IsSetCard(0x1a3)
end
-- 定义atkval追加攻击次数计算函数：返回自己怪兽区符合atkfilter条件的4星「异响鸣」怪兽数量
function s.atkval(e,c)
	-- 统计自己怪兽区表侧表示的4星「异响鸣」怪兽数量作为可额外攻击的次数
	return Duel.GetMatchingGroupCount(s.atkfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,nil)
end
-- 定义discon条件函数：仅在对方（tp~=ep）进行特殊召唤且当前无正在处理的连锁（不入连锁的特殊召唤之际）时允许发动
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查特殊召唤玩家是否为对方且当前连锁数为0（Duel.GetCurrentChain()==0）
	return tp~=ep and Duel.GetCurrentChain()==0
end
-- 定义distg目标函数：检查能否从自己场上以效果原因取除3个响鸣指示物，并设置无效召唤的操作信息；注：此处漏设了CATEGORY_DESTROY的SetOperationInfo
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动检查：确认自己场上是否存在至少3个响鸣指示物（0x6a）可供效果原因取除
	if chk==0 then return Duel.IsCanRemoveCounter(tp,1,0,0x6a,3,REASON_EFFECT) end
	-- 设置本次连锁的操作信息为使特殊召唤中的怪兽组eg的召唤无效（CATEGORY_DISABLE_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_DISABLE_SUMMON,eg,eg:GetCount(),0,0)
end
-- 定义disop效果处理函数：使对方的特殊召唤无效，然后若能取除3个响鸣指示物则中断效果并取除；【真实脚本缺陷】漏写了Duel.Destroy(eg,REASON_EFFECT)，导致被无效的怪兽未被破坏
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 调用Duel.NegateSummon(eg)使本次特殊召唤无效（注意：ocgcore中此函数仅设置STATUS_SUMMON_DISABLED状态，并不执行破坏，脚本在此后遗漏了Duel.Destroy(eg,REASON_EFFECT)）
	Duel.NegateSummon(eg)
	-- 检查自己场上当前是否仍可因效果原因取除3个响鸣指示物（0x6a）
	if Duel.IsCanRemoveCounter(tp,1,0,0x6a,3,REASON_EFFECT) then
		-- 插入效果中断Duel.BreakEffect()，使“那之后”取除指示物的处理与之前的召唤无效/破坏视为不同时处理
		Duel.BreakEffect()
		-- 从自己场上因效果原因取除3个响鸣指示物（0x6a）
		Duel.RemoveCounter(tp,1,0,0x6a,3,REASON_EFFECT)
	end
end
