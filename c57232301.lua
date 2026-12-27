--断影烈破
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：为让怪兽的效果发动而让手卡·场上的卡被表侧除外的场合才能发动。从除外的卡种类对应的以下让1个适用。
-- ●怪兽：场上1张表侧表示的魔法·陷阱卡的效果直到回合结束时无效。
-- ●魔法：自己抽2张。
-- ●陷阱：场上1只怪兽除外。
-- ②：这张卡为让怪兽的效果发动而被除外的场合才能发动。自己的除外状态的1张其他卡加入手卡。
local s,id,o=GetID()
-- 初始化「断影烈破」：注册永续陷阱的允许发动效果 e1、①效果 e2（配合合并延迟事件监听除外）、②效果 e3 以及仅注册一次的全局除外监听效果 ge1
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：为让怪兽的效果发动而让手卡·场上的卡被表侧除外的场合才能发动。从除外的卡种类对应的以下让1个适用。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"效果发动"
	e2:SetCategory(CATEGORY_DISABLE|CATEGORY_DRAW|CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_CUSTOM+id)
	e2:SetRange(LOCATION_SZONE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.actg)
	e2:SetOperation(s.acop)
	c:RegisterEffect(e2)
	local g=Group.CreateGroup()
	-- 注册合并延迟事件 EVENT_CUSTOM+id，将同一连锁内并发的 EVENT_REMOVE 合并到卡片组 g 中并在连锁结束后统一触发①效果
	aux.RegisterMergedDelayedEvent(c,id,EVENT_REMOVE,g)
	-- ②：这张卡为让怪兽的效果发动而被除外的场合才能发动。自己的除外状态的1张其他卡加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_REMOVE)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.thcon)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)
	if not s.global_check then
		s.global_check=true
		-- 实现①效果前置监听（记录因怪兽效果而除外的卡）以及①效果三种适用分支（怪兽：魔陷无效；魔法：抽2；陷阱：除外怪兽）的判定与选择准备（含第64/92行 LUA106 冗余传参与第95行漏传抽卡张数2的问题）
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_REMOVE)
		ge1:SetOperation(s.checkop)
		-- 向玩家0注册全局永续辅助效果 ge1 以监听双方全部的除外事件
		Duel.RegisterEffect(ge1,0)
	end
end
-- 全局除外监听回调：遍历本次被除外的卡，若原因效果 re 存在且其处理者是怪兽卡，则为被除外的卡登记重置于离场/除外外的标识效果 id
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	-- 使用 aux.Next 遍历被除外的卡片组 eg 中的每一张卡
	for tc in aux.Next(eg) do
		if re and re:GetHandler():IsType(TYPE_MONSTER) then
			tc:RegisterFlagEffect(id,RESET_EVENT+RESET_REMOVE,0,1)
		end
	end
end
-- 筛选符合①效果触发条件的除外卡：当前表侧表示、带有标识 id（为怪兽效果除外）、原因为 REASON_COST 且除外前位置在场上或手卡
function s.cfilter(c)
	return c:IsFaceup() and c:GetFlagEffect(id)~=0
		and c:IsReason(REASON_COST)
		and c:IsPreviousLocation(LOCATION_ONFIELD+LOCATION_HAND)
end
-- 筛选可被①效果“怪兽”分支无效的卡：魔法·陷阱卡且符合 aux.NegateAnyFilter（表侧表示且当前未被无效，陷阱怪兽也可匹配）
function s.disfiter(c)
	-- 判断卡片同时为魔法或陷阱类型且处于可被无效化的表侧状态
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and aux.NegateAnyFilter(c)
end
-- ①效果的发动校验与目标/标签设置：分别判定怪兽/魔法/陷阱三种分支是否满足发动条件，合并写入 e:SetCategory 与 e:SetLabel 供效果处理阶段读取
function s.actg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【轻微误写/LUA106】按 ocgcore libgroup.cpp:140-164，Group.Filter 参数为 (f, ex, ...)，第2个参数仅接受 Card/Group 作为排除对象，传入数值 1 会被静默忽略，后面的 nil 会作为多余变参传给仅接收1个参数的 s.cfilter 并被 Lua 丢弃；虽不影响运行结果，但属把 IsExists(f,1,nil) 习惯误写进 Filter，建议清理为 eg:Filter(s.cfilter,nil)
	local g=eg:Filter(s.cfilter,1,nil)
	-- 检查双方场上是否存在至少1张可被无效的表侧表示魔法·陷阱卡（用于怪兽分支条件 b1）
	local b1=Duel.IsExistingMatchingCard(s.disfiter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
		and g:IsExists(Card.IsType,1,nil,TYPE_MONSTER)
	-- 检查自己是否能按效果抽2张卡（用于魔法分支条件 b2）
	local b2=Duel.IsPlayerCanDraw(tp,2)
		and g:IsExists(Card.IsType,1,nil,TYPE_SPELL)
	-- 检查双方怪兽区是否存在至少1只可被除外的怪兽（用于陷阱分支条件 b3）
	local b3=Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
		and g:IsExists(Card.IsType,1,nil,TYPE_TRAP)
	if chk==0 then return b1 or b2 or b3 end
	local category=0
	local label=0
	if b1 then
		category=category|CATEGORY_DISABLE
		label=label|TYPE_MONSTER
	end
	if b2 then
		category=category|CATEGORY_DRAW
		label=label|TYPE_SPELL
	end
	if b3 then
		category=category|CATEGORY_REMOVE
		label=label|TYPE_TRAP
	end
	e:SetCategory(category)
	e:SetLabel(label)
end
-- ①效果的处理函数：读取 e:GetLabel() 判断发动时满足的卡种类，让玩家从可用分支中选1项并适用对应效果（注：第92行 g 未使用且含 LUA106 冗余传参；第95行漏传参数 2 存在真实逻辑缺陷）
function s.acop(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	local label=e:GetLabel()
	-- 【轻微误写/LUA106+死代码】同第64行，eg:Filter(s.cfilter,1,nil) 误传数值占位符 1（libgroup.cpp 会忽略，不影响运行）；且此处得到的局部变量 g 在 s.acop 中完全未被使用（后续已改用 e:GetLabel() 判断），建议整行删除或至少改为 nil
	local g=eg:Filter(s.cfilter,1,nil)
	-- 重新检查双方场上是否仍存在至少1张可被无效的表侧表示魔法·陷阱卡（用于处理阶段怪兽分支 b1）
	local b1=Duel.IsExistingMatchingCard(s.disfiter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
		and label&TYPE_MONSTER~=0
	-- 【额外缺陷】此处调用 Duel.IsPlayerCanDraw(tp) 漏传了抽卡数量参数 2（s.actg 第67行传了 2）；据 ocgcore libduel.cpp:4304-4319，省略 count 默认为 0，仅检查是否允许抽卡而不校验卡组剩余数是否 >=2，若发动后卡组不足2张仍会允许选择抽2分支
	local b2=Duel.IsPlayerCanDraw(tp)
		and label&TYPE_SPELL~=0
	-- 重新检查双方怪兽区是否仍存在至少1只可被除外的怪兽（用于处理阶段陷阱分支 b3）
	local b3=Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
		and label&TYPE_TRAP~=0
	if not b1 and not b2 and not b3 then return end
	-- 通过 aux.SelectFromOptions 让己方从当前满足条件的分支（怪兽/魔法/陷阱）中选择1项执行
	local op=aux.SelectFromOptions(tp,
		{b1,aux.Stringid(id,2),1},  --"怪兽：魔陷无效"
		{b2,aux.Stringid(id,3),2},  --"魔法：抽卡"
		{b3,aux.Stringid(id,4),3})  --"陷阱：怪兽除外"
	if op==1 then
		-- 向己方发送选择提示“请选择要无效的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
		-- 让己方从双方场上选择1张可被无效的表侧表示魔法·陷阱卡
		local sg=Duel.SelectMatchingCard(tp,s.disfiter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
		if sg:GetCount()>0 then
			-- 向双方展示被选中的卡片（不取对象效果的视觉指示）
			Duel.HintSelection(sg)
			local tc=sg:GetFirst()
			-- 使与所选卡片相关的连锁效果无效化，翻里侧时重置
			Duel.NegateRelatedChain(tc,RESET_TURN_SET)
			-- ●怪兽：场上1张表侧表示的魔法·陷阱卡的效果直到回合结束时无效。（施加 EFFECT_DISABLE，带 CANNOT_DISABLE）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e1)
			-- ●怪兽：场上1张表侧表示的魔法·陷阱卡的效果直到回合结束时无效。（施加 EFFECT_DISABLE_EFFECT，带 RESET_TURN_SET 与 CANNOT_DISABLE）
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetValue(RESET_TURN_SET)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e2)
			if tc:IsType(TYPE_TRAPMONSTER) then
				-- ●怪兽：场上1张表侧表示的魔法·陷阱卡的效果直到回合结束时无效。（若目标是陷阱怪兽则额外施加 EFFECT_DISABLE_TRAPMONSTER）
				local e3=Effect.CreateEffect(c)
				e3:SetType(EFFECT_TYPE_SINGLE)
				e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
				e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
				tc:RegisterEffect(e3)
			end
		end
	elseif op==2 then
		-- ●魔法：自己抽2张。（按效果抽2张卡）
		Duel.Draw(tp,2,REASON_EFFECT)
	elseif op==3 then
		-- 获取双方怪兽区所有可被除外的怪兽
		local tg=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
		if tg:GetCount()>0 then
			-- 向己方发送选择提示“请选择要除外的卡”
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
			local sg=tg:Select(tp,1,1,nil)
			-- 向双方展示被选中的怪兽（不取对象效果的视觉指示）
			Duel.HintSelection(sg)
			-- ●陷阱：场上1只怪兽除外。（以表侧表示按效果除外）
			Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
		end
	end
end
-- ②效果发动条件：这张卡因支付代价（REASON_COST）而被除外，且原因效果 re 是已发动的怪兽效果（注：未做 re 非空判断，若存在无 re 的 REASON_COST 情况可能触发 nil 报错，建议改为 re and re:IsActivated()）
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_COST) and re:IsActivated() and re:IsActiveType(TYPE_MONSTER)
end
-- 筛选可加入手卡的除外状态卡片
function s.thfilter(c)
	return c:IsAbleToHand()
end
-- ②效果的发动校验与信息设置：确认自己除外区存在自身以外至少1张可加入手卡的卡，并登记 CATEGORY_TOHAND 操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查：确认自己除外区除了这张卡自身以外至少有1张可加入手卡的卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_REMOVED,0,1,e:GetHandler()) end
	-- 登记从自己除外区将1张卡加入手卡的操作信息（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_REMOVED)
end
-- ②效果的处理函数：从自己除外区选择自身以外1张可加入手卡的卡，展示后加入手卡
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向己方发送选择提示“请选择要加入手牌的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让己方从自己除外区选择1张（排除若仍与本效果有联系的自身）可加入手卡的卡
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_REMOVED,0,1,1,aux.ExceptThisCard(e))
	if g:GetCount()>0 then
		-- 向双方展示被选中的除外卡
		Duel.HintSelection(g)
		-- 将所选卡片按效果原因加入其持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
	end
end
