--耀聖の波詩ディーナ
-- 效果：
-- 这个卡名的①的方法的特殊召唤1回合只能有1次，②③的效果1回合各能使用1次。
-- ①：这张卡可以从手卡往自己的中央的主要怪兽区域特殊召唤。
-- ②：自己主要阶段才能发动。从卡组把1张「耀圣」永续魔法卡在自己场上表侧表示放置。
-- ③：对方回合才能发动。自己的主要怪兽区域的这张卡和中央的怪兽的位置交换。那之后，可以把对方手卡随机选1张直到结束阶段表侧除外。
local s,id,o=GetID()
-- 初始化「耀圣之波诗 狄娜」的卡片效果：注册①从手卡特殊召唤到中央主要怪兽区的规则效果e1、②主要阶段从卡组放置「耀圣」永续魔法的起动效果e2、③对方回合交换位置并可暂时除外对方手卡的诱发即时效果e3
function s.initial_effect(c)
	-- 这个卡名的①的方法的特殊召唤1回合只能有1次，①：这张卡可以从手卡往自己的中央的主要怪兽区域特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.spcon)
	e1:SetValue(s.spval)
	c:RegisterEffect(e1)
	-- ②：自己主要阶段才能发动。从卡组把1张「耀圣」永续魔法卡在自己场上表侧表示放置。（1回合1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"放置魔法"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.ptg)
	e2:SetOperation(s.pop)
	c:RegisterEffect(e2)
	-- ③：对方回合才能发动。自己的主要怪兽区域的这张卡和中央的怪兽的位置交换。那之后，可以把对方手卡随机选1张直到结束阶段表侧除外。（1回合1次）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"交换位置"
	e3:SetCategory(CATEGORY_REMOVE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_END_PHASE)
	e3:SetCondition(s.chcon)
	e3:SetTarget(s.chtg)
	e3:SetOperation(s.chop)
	c:RegisterEffect(e3)
end
-- ①效果的特殊召唤条件函数：检查自己的中央主要怪兽区域（位掩码0x4，即2号格）是否有可用空位
function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 调用Duel.GetLocationCount并指定区域掩码0x4，判定自己中央主要怪兽区域是否存在可用空格
	return Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,0x4)>0
end
-- ①效果的特殊召唤参数函数：返回召唤类型0和限定区域掩码0x4（中央主要怪兽区域）
function s.spval(e,c)
	return 0,0x4
end
-- ②效果的过滤函数：筛选卡组中「耀圣」（0x1d8）永续魔法卡，且未处于禁止状态、满足场上唯一性检查
function s.pfilter(c,tp)
	return c:IsAllTypes(TYPE_CONTINUOUS+TYPE_SPELL) and c:IsSetCard(0x1d8)
		and not c:IsForbidden() and c:CheckUniqueOnField(tp)
end
-- ②效果的Target函数：发动前检查自己魔法与陷阱区域有空位且卡组存在符合条件的「耀圣」永续魔法卡
function s.ptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己魔法与陷阱区域是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查卡组中是否存在符合s.pfilter条件的「耀圣」永续魔法卡
		and Duel.IsExistingMatchingCard(s.pfilter,tp,LOCATION_DECK,0,1,nil,tp) end
end
-- ②效果的Operation函数：从卡组选择1张「耀圣」永续魔法卡表侧表示放置到自己场上
function s.pop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时再次检查自己魔法与陷阱区域是否有空位，无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	-- 发送选择要放置到场上的卡的客户端提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
	-- 从卡组选择1张符合条件的「耀圣」永续魔法卡并取出首张卡
	local tc=Duel.SelectMatchingCard(tp,s.pfilter,tp,LOCATION_DECK,0,1,1,nil,tp):GetFirst()
	-- 若选中卡片，则将其表侧表示放置到自己的魔法与陷阱区域并立即适用其效果
	if tc then Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) end
end
-- ③效果的发动条件函数：这张卡位于自己的主要怪兽区域（序号<5）且当前为对方回合
function s.chcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定自身序号小于5（位于主要怪兽区域）且当前回合玩家为对方（1-tp）
	return e:GetHandler():GetSequence()<5 and Duel.GetTurnPlayer()==1-tp
end
-- ③效果的过滤函数：匹配位于中央主要怪兽区域（序号为2）的怪兽
function s.chfilter(c)
	return c:GetSequence()==2
end
-- ③效果的Target函数：发动前检查自己主要怪兽区域存在除自身以外的中央怪兽
function s.chtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 确认除自身外，自己中央主要怪兽区域（序号2）存在可交换位置的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.chfilter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
end
-- ③效果的Operation函数：将自身与中央怪兽交换位置；若位置确实发生变化，则可任意选择将对方1张手卡随机表侧除外直到结束阶段
function s.chop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local cs=c:GetSequence()
	if not c:IsRelateToChain() or not c:IsControler(tp) or cs>4 or cs==2 then return end
	-- 获取自己中央主要怪兽区域（序号为2）的怪兽组
	local g=Duel.GetMatchingGroup(s.chfilter,tp,LOCATION_MZONE,0,nil)
	if g:GetCount()==1 then
		local tc=g:GetFirst()
		-- 交换自身c与中央怪兽tc的怪兽区域位置
		Duel.SwapSequence(c,tc)
		if c:GetSequence()==cs then return end
		-- 检查对方手卡是否存在可以被除外的卡片
		if Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_HAND,1,nil)
			-- 询问控制者是否发动后续的随机除外对方手卡处理
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否除外手卡？"
			-- 插入中断处理，使交换位置与后续除外手卡视为不同时处理
			Duel.BreakEffect()
			-- 【提示缺陷】此处误用了HINTMSG_RTOHAND（请选择要返回手牌的卡），与卡文「表侧除外」不符，应改为HINTMSG_REMOVE
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
			-- 从对方手卡中可被除外的卡片里随机选择1张
			local rg=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,0,LOCATION_HAND,nil):RandomSelect(tp,1)
			-- 为被随机选中的对方手卡显示选取提示动画
			Duel.HintSelection(rg)
			local rc=rg:GetFirst()
			-- 【真实脚本缺陷/YGO402】rg本就在对方手卡(LOCATION_HAND)中，此处调用Duel.SendtoHand(rg,nil,REASON_EFFECT)属于明显的复制粘贴残留误写（配合第82行误用的HINTMSG_RTOHAND）。不应为此给e3补写CATEGORY_TOHAND，正确修法是删除本行多余的SendtoHand调用
			Duel.SendtoHand(rg,nil,REASON_EFFECT)
			-- 将该张对方手卡表侧表示除外（未带REASON_TEMPORARY，配合后续结束阶段持续效果e1手动送回手卡）
			Duel.Remove(rc,POS_FACEUP,REASON_EFFECT)
			-- 洗切对方手卡
			Duel.ShuffleHand(1-tp)
			local fid=c:GetFieldID()
			-- 那之后，可以把对方手卡随机选1张直到结束阶段表侧除外。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			e1:SetCode(EVENT_PHASE+PHASE_END)
			e1:SetCountLimit(1)
			e1:SetLabel(fid)
			e1:SetLabelObject(rc)
			e1:SetCondition(s.retcon)
			e1:SetOperation(s.retop)
			e1:SetReset(RESET_PHASE+PHASE_END)
			-- 注册在结束阶段触发的持续效果e1，用于在回合结束时将标记匹配的除外卡送回对方手卡
			Duel.RegisterEffect(e1,tp)
			rc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,EFFECT_FLAG_CLIENT_HINT,1,fid,aux.Stringid(id,3))  --"直到结束阶段除外"
		end
	end
end
-- 结束阶段返回效果的条件函数：检查目标卡上的标识值是否与发动时记录的fid一致，不一致则重置效果并返回false
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc:GetFlagEffectLabel(id)==e:GetLabel() then
		return true
	else
		e:Reset()
		return false
	end
end
-- 结束阶段返回效果的处理函数：提示发动卡并把被除外的卡以效果送回持有者手卡
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	-- 显示「耀圣之波诗 狄娜」的卡片提示动画（不入连锁的延迟处理）
	Duel.Hint(HINT_CARD,0,id)
	local tc=e:GetLabelObject()
	-- 在结束阶段将之前表侧除外的卡片送回持有者手卡（此为延迟持续效果的回收处理，本身无需在e3的SetCategory中添加CATEGORY_TOHAND）
	Duel.SendtoHand(tc,nil,REASON_EFFECT)
end
