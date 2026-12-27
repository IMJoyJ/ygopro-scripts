--ヴァルモニカの異神－ジュラルメ
-- 效果：
-- 效果怪兽1只
-- 这张卡的连接召唤若非自己的灵摆区域的天使族怪兽卡的响鸣指示物是3个以上的场合则不能进行，自己对「异响鸣之异神-光耀天使」1回合只能有1次特殊召唤。
-- ①：这张卡连接召唤的场合，以最多有自己的灵摆区域的响鸣指示物数量的对方场上的怪兽为对象才能发动。那些怪兽破坏。
-- ②：把自己的灵摆区域3个响鸣指示物取除才能发动。这个回合，这张卡在同1次的战斗阶段中可以作3次攻击。
local s,id,o=GetID()
-- 初始化卡片：设置苏生限制、连接召唤手续（效果怪兽1只）及自身特殊召唤次数限制，注册连接召唤限制、①连接召唤时破坏对方怪兽、②取除3个响鸣指示物获得3次攻击效果
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 【真实脚本缺陷/YGO318】为这张卡添加连接召唤手续（效果怪兽1只），但素材过滤使用了通用谓词Card.IsType而非素材专用接口Card.IsLinkType；核查ocgcore/card.cpp的get_link_type()可知，在魔陷区的卡作为连接素材时返回data.type | TYPE_MONSTER，使用Card.IsType会在这种场景下漏判效果怪兽类型，应改为Card.IsLinkType
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsType,TYPE_EFFECT),1,1)
	-- 这张卡的连接召唤若非自己的灵摆区域的天使族怪兽卡的响鸣指示物是3个以上的场合则不能进行
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SPSUMMON_COST)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCost(s.spcost)
	c:RegisterEffect(e1)
	c:SetSPSummonOnce(id)
	-- ①：这张卡连接召唤的场合，以最多有自己的灵摆区域的响鸣指示物数量的对方场上的怪兽为对象才能发动。那些怪兽破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e2:SetCondition(s.descon)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
	-- ②：把自己的灵摆区域3个响鸣指示物取除才能发动。这个回合，这张卡在同1次的战斗阶段中可以作3次攻击。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(s.tacon)
	e3:SetCost(s.tacost)
	e3:SetTarget(s.tatg)
	e3:SetOperation(s.taop)
	c:RegisterEffect(e3)
end
s.mentioned_counter={
	[0x6a]=true,
}
-- 连接召唤限制过滤函数：检查卡片原本种族为天使族、原本类型为怪兽卡且带有至少3个响鸣指示物（0x6a）
function s.cfilter(c)
	return c:GetOriginalRace()&RACE_FAIRY>0 and c:GetOriginalType()&TYPE_MONSTER>0 and c:GetCounter(0x6a)>2
end
-- 连接召唤代价/限制函数：若为连接召唤则要求自己灵摆区存在满足cfilter的卡
function s.spcost(e,c,tp,st)
	if st&SUMMON_TYPE_LINK~=SUMMON_TYPE_LINK then return true end
	-- 检查自己灵摆区是否存在原本为天使族怪兽且响鸣指示物达到3个以上的卡
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_PZONE,0,1,nil)
end
-- ①效果发动条件函数：判断这张卡是否是通过连接召唤特殊召唤成功的
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
-- ①效果对象函数：检查并统计自己灵摆区的响鸣指示物总数，选择最多该数量的对方怪兽为对象
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) end
	local ct=0
	-- 获取自己灵摆区的全部卡片组g
	local g=Duel.GetFieldGroup(tp,LOCATION_PZONE,0)
	-- 遍历自己灵摆区的卡，累加所有响鸣指示物（0x6a）的数量到ct
	for tc in aux.Next(g) do ct=ct+tc:GetCounter(0x6a) end
	-- 发动前检查（chk==0）灵摆区至少有1个响鸣指示物，且对方场上至少有1只可成为对象的怪兽
	if chk==0 then return ct>0 and Duel.IsExistingTarget(nil,tp,0,LOCATION_MZONE,1,nil) end
	-- 向玩家tp发送提示消息：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家tp从对方怪兽区选择1至ct只怪兽作为对象
	local g=Duel.SelectTarget(tp,nil,tp,0,LOCATION_MZONE,1,ct,nil)
	-- 登记当前连锁的破坏操作信息（CATEGORY_DESTROY），目标为所选怪兽组g
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
end
-- ①效果处理函数：破坏仍与当前连锁有联系的全部对象怪兽
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取仍与当前连锁有联系的全部对象卡并以效果原因破坏
	Duel.Destroy(Duel.GetTargetsRelateToChain(),REASON_EFFECT)
end
-- ②效果发动条件函数：判断当前回合玩家能否进入战斗阶段
function s.tacon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家能否进入战斗阶段（Duel.IsAbleToEnterBP）
	return Duel.IsAbleToEnterBP()
end
-- 代价辅助检查函数：计算所选卡组中最多可取除的响鸣指示物总数是否达到3个以上
function s.chk(g,tp)
	local tl=0
	-- 遍历卡片组g中的每一张灵摆区卡片tc
	for tc in aux.Next(g) do
		local ct=0
		for i=1,3 do
			if tc:IsCanRemoveCounter(tp,0x6a,i,REASON_COST) then ct=i end
		end
		tl=tl+ct
	end
	return tl>2
end
-- ②效果代价函数：检查并分3次从自己灵摆区表侧卡上取除合计3个响鸣指示物（0x6a）
function s.tacost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己灵摆区的全部卡片组g
	local g=Duel.GetFieldGroup(tp,LOCATION_PZONE,0)
	if chk==0 then return g:CheckSubGroup(s.chk,1,99,tp) end
	local ct=0
	while ct<3 do
		-- 向玩家tp发送提示消息：请选择表侧表示的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
		local tc=g:FilterSelect(tp,Card.IsCanRemoveCounter,1,1,nil,tp,0x6a,1,REASON_COST):GetFirst()
		tc:RemoveCounter(tp,0x6a,1,REASON_COST)
		ct=ct+1
	end
end
-- ②效果目标函数：发动前检查本卡当前未受到EFFECT_EXTRA_ATTACK（增加攻击次数）效果影响
function s.tatg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetEffectCount(EFFECT_EXTRA_ATTACK)==0 end
end
-- ②效果处理函数：为这张卡注册直到回合结束可额外攻击2次（即共计3次攻击）的效果
function s.taop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 这个回合，这张卡在同1次的战斗阶段中可以作3次攻击。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EXTRA_ATTACK)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	e1:SetValue(2)
	c:RegisterEffect(e1)
end
