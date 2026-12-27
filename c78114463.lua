--神の密告
-- 效果：
-- 这张卡也能把自己场上1张其他的里侧表示的陷阱卡给对方观看，在盖放的回合发动。
-- ①：魔法·陷阱卡发动时，可以从以下选择1个发动。
-- ●支付1500基本分才能发动。那个发动无效并破坏。这个回合，双方不能把破坏的那张卡以及原本卡名和那张卡相同的卡的效果发动。
-- ●支付3000基本分才能发动。那个发动无效并除外。那之后，对方把原本卡名和这个效果除外的卡相同的卡从自身的手卡·卡组全部除外。
local s,id,o=GetID()
-- 初始化卡片「神之密告」：注册①效果（发动魔法·陷阱卡时的二选一反击效果）与②效果外文本（盖放回合发动手续）
function s.initial_effect(c)
	-- ①：魔法·陷阱卡发动时，可以从以下选择1个发动。（●支付1500基本分无效并破坏；●支付3000基本分无效并除外）。【真实缺陷YGO402】：e1:SetCategory仅写了CATEGORY_NEGATE+CATEGORY_DESTROY，漏写了第二个分支对应的CATEGORY_REMOVE
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCondition(s.condition)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 这张卡也能把自己场上1张其他的里侧表示的陷阱卡给对方观看，在盖放的回合发动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,3))  --"适用「神之密告」的效果来发动"
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetCondition(s.accon)
	e2:SetCost(s.accost)
	c:RegisterEffect(e2)
end
-- 定义①效果的发动条件函数condition：检查触发连锁的是魔法·陷阱卡的发动且其发动可以被无效
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 确认当前连锁re属于卡的发动（EFFECT_TYPE_ACTIVATE）且该连锁ev可被无效
	return re:IsHasType(EFFECT_TYPE_ACTIVATE) and Duel.IsChainNegatable(ev)
end
-- 定义①效果的发动代价函数cost：检查两个选项是否满足LP与除外条件，让玩家二选一并记录至Label后支付对应LP
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否能支付1500基本分（选项1可用性）
	local b1=Duel.CheckLPCost(tp,1500)
	-- 检查自己是否能支付3000基本分且允许玩家进行除外操作（选项2可用性）
	local b2=Duel.CheckLPCost(tp,3000) and Duel.IsPlayerCanRemove(tp)
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 or b2 then
		-- 让自己在可用的选项中选择：1为「无效并破坏」，2为「无效并除外」
		op=aux.SelectFromOptions(tp,
			{b1,aux.Stringid(id,1),1},  --"无效并破坏"
			{b2,aux.Stringid(id,2),2})  --"无效并除外"
	end
	e:SetLabel(op)
	if op==1 then
		-- 选项1：支付1500基本分
		Duel.PayLPCost(tp,1500)
	elseif op==2 then
		-- 选项2：支付3000基本分
		Duel.PayLPCost(tp,3000)
	end
end
-- 定义①效果的发动目标与校验函数target：登记无效发动信息，在未检查代价时补充选择选项，并按所选分支登记破坏或除外的操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local b1=true
	-- 检查自己当前是否允许进行除外操作（选项2可用性）
	local b2=Duel.IsPlayerCanRemove(tp)
	-- 登记连锁操作信息：使该魔法·陷阱卡的发动无效
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	local op=0
	if not e:IsCostChecked() then
		-- 若此前未执行代价检查（如被复制效果），在此处让玩家二选一
		op=aux.SelectFromOptions(tp,
			{b1,aux.Stringid(id,1),1},  --"无效并破坏"
			{b2,aux.Stringid(id,2),2})  --"无效并除外"
	else
		op=e:GetLabel()
	end
	e:SetLabel(op)
	if op==1 then
		if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
			-- 选项1分支：若对象可破坏且与连锁关联，则登记破坏该卡的操作信息
			Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
		end
	else
		if re:GetHandler():IsAbleToRemove() and re:GetHandler():IsRelateToEffect(re) then
			-- 选项2分支：若对象可除外且与连锁关联，则登记除外该卡的操作信息
			Duel.SetOperationInfo(0,CATEGORY_REMOVE,eg,1,0,0)
		end
	end
end
-- 定义同名除外过滤函数rmfilter：筛选可被指定玩家除外且原本卡名与tc相同的卡
function s.rmfilter(c,tp,tc)
	return c:IsAbleToRemove(tp) and c:IsOriginalCodeRule(tc:GetOriginalCodeRule())
end
-- 定义①效果的处理函数activate：按e:GetLabel()执行选项1（无效并破坏+本回合双方封锁同名发动）或选项2（无效并除外+BreakEffect后除外对方手卡·卡组同名卡）。【真实缺陷YGO402】：选项2调用了Duel.Remove但e1:SetCategory漏写了CATEGORY_REMOVE
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==1 then
		-- 选项1：使魔法·陷阱卡的发动无效，并确认该卡仍与原连锁ev关联
		if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToChain(ev)
			-- 将发动被无效的卡破坏，若破坏成功则进入回合发动封锁处理
			and Duel.Destroy(eg,REASON_EFFECT)~=0 then
			-- 这个回合，双方不能把破坏的那张卡以及原本卡名和那张卡相同的卡的效果发动。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_FIELD)
			e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
			e1:SetCode(EFFECT_CANNOT_ACTIVATE)
			e1:SetTargetRange(1,1)
			e1:SetValue(s.aclimit)
			e1:SetLabelObject(re:GetHandler())
			e1:SetReset(RESET_PHASE+PHASE_END)
			-- 将本回合双方不能发动该原本卡名卡片效果的限制注册到自己玩家
			Duel.RegisterEffect(e1,tp)
		end
	elseif e:GetLabel()==2 then
		-- 选项2：使魔法·陷阱卡的发动无效，并确认该卡仍与原连锁ev关联
		if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToChain(ev)
			-- 【真实脚本缺陷 / YGO402】：此处调用了 Duel.Remove 将发动被无效的卡除外（且第95行亦除外对方手卡·卡组同名卡，target也登记了CATEGORY_REMOVE的OperationInfo），但所属发动型效果 e1 的 SetCategory 仅写了 CATEGORY_NEGATE+CATEGORY_DESTROY，漏写了 CATEGORY_REMOVE，导致依赖静态分类的检测遗漏该除外处理。应在 e1:SetCategory 中补充 CATEGORY_REMOVE
			and Duel.Remove(eg,POS_FACEUP,REASON_EFFECT)~=0 then
			-- 获取对方手卡·卡组中可被对方除外且原本卡名与被除外卡相同的全部卡片组g
			local g=Duel.GetMatchingGroup(s.rmfilter,tp,0,LOCATION_HAND+LOCATION_DECK,nil,1-tp,re:GetHandler())
			if g:GetCount()>0 then
				-- 插入BreakEffect，使后续除外手卡·卡组同名卡的处理视为不同时处理（「那之后」）
				Duel.BreakEffect()
				-- 让对方把选出的手卡·卡组同名卡全部表侧除外
				Duel.Remove(g,POS_FACEUP,REASON_EFFECT,1-tp)
			end
		end
	end
end
-- 定义发动限制过滤函数aclimit：禁止发动原本卡名与被破坏卡（LabelObject）相同的卡的效果
function s.aclimit(e,re,tp)
	local c=re:GetHandler()
	local tc=e:GetLabelObject()
	return c:IsOriginalCodeRule(tc:GetOriginalCodeRule())
end
-- 定义盖放回合发动条件函数accon：检查这张卡是否为本回合盖放且当前位于场上
function s.accon(e)
	return e:GetHandler():IsStatus(STATUS_SET_TURN) and e:GetHandler():IsLocation(LOCATION_ONFIELD)
end
-- 定义盖放回合发动确认对象过滤函数cfilter：筛选里侧表示的陷阱卡
function s.cfilter(c)
	return c:IsFacedown() and c:IsType(TYPE_TRAP)
end
-- 定义盖放回合发动代价函数accost：选择自己魔法与陷阱区除自身外的1张里侧陷阱卡给对方观看
function s.accost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测（chk==0）时检查自己魔法与陷阱区是否存在除自身外的里侧陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_SZONE,0,1,e:GetHandler()) end
	-- 向自己发送选择给对方确认的里侧陷阱卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	-- 让自己在自己魔法与陷阱区选择1张除自身外的里侧陷阱卡
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_SZONE,0,1,1,e:GetHandler())
	-- 将选中的里侧陷阱卡展示给对方确认
	Duel.ConfirmCards(1-tp,g)
end
