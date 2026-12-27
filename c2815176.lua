--ヴァルモニカの神異－ゼブフェーラ
-- 效果：
-- 效果怪兽1只
-- 这张卡的连接召唤若非自己的灵摆区域的恶魔族怪兽卡的响鸣指示物是3个以上的场合则不能进行，自己对「异响鸣之神异-风暴恶魔」1回合只能有1次特殊召唤。
-- ①：自己场上的卡被战斗·效果破坏的场合，可以作为代替把自己的灵摆区域3个响鸣指示物取除。
-- ②：对方回合1次，以自己的墓地·除外状态的1张「异响鸣」通常魔法·通常陷阱卡为对象才能发动。那张魔法·陷阱卡发动时的效果适用。
local s,id,o=GetID()
-- 初始化卡片效果：设置复苏限制、连接召唤手续及连接召唤条件(e1)、1回合1次特召限制、代破永续效果(e2)和复制异响鸣魔陷的诱发即时效果(e3)
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 【真实脚本缺陷/YGO318】连接召唤手续 `aux.AddLinkProcedure` 的素材过滤使用了通用谓词 `Card.IsType`，而非素材专用接口 `Card.IsLinkType`。据 `ocgcore/card.cpp:643-647`，`get_link_type()` 会专门处理处于魔陷区作为连接素材的怪兽卡（返回 `data.type | TYPE_MONSTER`），而普通 `Card.IsType` 仅检查当前 `get_type()`。实战影响：遇到将魔陷区的卡当作怪兽等追加素材属性/类型的效果时可能误判合法连接素材。正确写法：改用 `aux.FilterBoolFunction(Card.IsLinkType,TYPE_EFFECT)`。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsType,TYPE_EFFECT),1,1)
	-- 这张卡的连接召唤若非自己的灵摆区域的恶魔族怪兽卡的响鸣指示物是3个以上的场合则不能进行
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SPSUMMON_COST)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCost(s.spcost)
	c:RegisterEffect(e1)
	c:SetSPSummonOnce(id)
	-- ①：自己场上的卡被战斗·效果破坏的场合，可以作为代替把自己的灵摆区域3个响鸣指示物取除。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(s.desreptg)
	e2:SetValue(s.desrepval)
	e2:SetOperation(s.desrepop)
	c:RegisterEffect(e2)
	-- ②：对方回合1次，以自己的墓地·除外状态的1张「异响鸣」通常魔法·通常陷阱卡为对象才能发动。那张魔法·陷阱卡发动时的效果适用。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCondition(s.cpcon)
	e3:SetTarget(s.cptg)
	e3:SetOperation(s.cpop)
	c:RegisterEffect(e3)
end
s.mentioned_counter={
	[0x6a]=true,
}
-- 召唤条件过滤函数：筛选原本种族为恶魔族、原本类型为怪兽且带有3个以上响鸣指示物(0x6a)的卡
function s.cfilter(c)
	return c:GetOriginalRace()&RACE_FIEND>0 and c:GetOriginalType()&TYPE_MONSTER>0 and c:GetCounter(0x6a)>2
end
-- 特殊召唤代价检查函数：若为连接召唤，则要求自己灵摆区域存在满足cfilter条件的卡；其他方式特召直接放行
function s.spcost(e,c,tp,st)
	if st&SUMMON_TYPE_LINK~=SUMMON_TYPE_LINK then return true end
	-- 检查自己灵摆区域是否存在至少1只满足cfilter条件的恶魔族怪兽卡
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_PZONE,0,1,nil)
end
-- 代破子组检查函数：统计所选灵摆区域卡片组合合计可作为代价取除的响鸣指示物数量是否达到3个以上
function s.desrepchk(g,tp)
	local tl=0
	-- 遍历灵摆区域卡片组g中的每一张卡tc
	for tc in aux.Next(g) do
		local ct=0
		for i=1,3 do
			if tc:IsCanRemoveCounter(tp,0x6a,i,REASON_COST) then ct=i end
		end
		tl=tl+ct
	end
	return tl>2
end
-- 代破对象过滤函数：筛选己方场上因战斗或效果将被破坏且尚未被其他效果代替破坏的卡
function s.desrepfilter(c,tp)
	return c:IsReason(REASON_BATTLE+REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
		and c:IsControler(tp) and c:IsOnField()
end
-- 代替破坏的目标判定函数：检查被破坏卡片组中是否存在符合己方代破条件的卡，且灵摆区域合计可取除3个以上指示物
function s.desreptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 获取自己灵摆区域的全部卡片组
	local g=Duel.GetFieldGroup(tp,LOCATION_PZONE,0)
	if chk==0 then return eg:IsExists(s.desrepfilter,1,nil,tp)
		and g:CheckSubGroup(s.desrepchk,1,2) end
	-- 询问己方玩家是否适用代替破坏效果
	return Duel.SelectEffectYesNo(tp,c,96)
end
-- 代替破坏的适用范围判定函数：返回单张卡c是否符合本效果的代破条件
function s.desrepval(e,c)
	return s.desrepfilter(c,e:GetHandlerPlayer())
end
-- 代替破坏的处理函数：提示发动本卡并分3次从自己灵摆区域累计取除3个响鸣指示物
function s.desrepop(e,tp,eg,ep,ev,re,r,rp)
	-- 向双方显示本卡发动的提示动画（不入连锁）
	Duel.Hint(HINT_CARD,0,id)
	-- 获取自己灵摆区域的全部卡片组
	local g=Duel.GetFieldGroup(tp,LOCATION_PZONE,0)
	local ct=0
	while ct<3 do
		-- 向己方玩家发送选择提示：“请选择表侧表示的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
		local tc=g:FilterSelect(tp,Card.IsCanRemoveCounter,1,1,nil,tp,0x6a,1,REASON_COST):GetFirst()
		tc:RemoveCounter(tp,0x6a,1,REASON_COST)
		ct=ct+1
	end
end
-- 效果②的发动条件：检查当前是否是对方回合
function s.cpcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前回合玩家是否等于对方(1-tp)
	return Duel.GetTurnPlayer()==1-tp
end
-- 效果②的过滤函数：筛选墓地或表侧除外状态、卡名含有「异响鸣」(0x1a3)、类型为通常魔法或通常陷阱且发动时效果可适用的卡
function s.filter(c)
	local typ=c:GetType()
	return c:IsFaceupEx() and c:IsSetCard(0x1a3) and (typ==TYPE_SPELL or typ==TYPE_TRAP)
		and c:CheckActivateEffect(false,true,false)
end
-- 效果②的目标函数：取1张「异响鸣」通常魔法·通常陷阱卡为对象，执行其发动时的取对象与参数检查并记录关联效果
function s.cptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		local te=e:GetLabelObject()
		local tg=te:GetTarget()
		return tg and tg(e,tp,eg,ep,ev,re,r,rp,0,chkc)
	end
	-- 发动条件检查：确认自己墓地或除外状态中是否存在满足filter条件的卡
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	-- 向己方玩家发送选择提示：“请选择效果的对象”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让己方从墓地或除外状态选择1张满足filter条件的卡作为对象并获取该卡
	local tc=Duel.SelectTarget(tp,s.filter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil):GetFirst()
	local te,ceg,cev,cre,cr,crp=tc:CheckActivateEffect(false,true,true)
	-- 清除当前连锁的对象标记，以便随后改由被复制的魔法·陷阱卡的目标函数重新建立对象关系
	Duel.ClearTargetCard()
	tc:CreateEffectRelation(e)
	local tg=te:GetTarget()
	if tg then tg(e,tp,ceg,cev,cre,cr,crp,1) end
	te:SetLabelObject(e:GetLabelObject())
	e:SetLabelObject(te)
	-- 清除当前连锁的操作信息(OperationInfo)，避免对手针对被复制卡片原本的效果信息错误响应
	Duel.ClearOperationInfo(0)
end
-- 效果②的处理函数：确认被复制的对象卡仍与本效果保持联系后，调用该魔法·陷阱卡发动时的Operation逻辑适用效果
function s.cpop(e,tp,eg,ep,ev,re,r,rp)
	local te=e:GetLabelObject()
	if not (te and te:GetHandler():IsRelateToEffect(e)) then return end
	e:SetLabelObject(te:GetLabelObject())
	local op=te:GetOperation()
	if op then op(e,tp,eg,ep,ev,re,r,rp) end
end
