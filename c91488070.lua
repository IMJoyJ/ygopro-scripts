--ゴーストリック・ガーデン
local s,id,o=GetID()
-- 定义鬼计花园的初始化函数，注册场地魔法的发动、仅限1次的「鬼计」怪兽检索效果，以及监听对手效果送墓并触发二选一效果的体系
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	c:RegisterEffect(e1)
	-- ①：这张卡在场上存在期间只能有1次，自己主要阶段才能发动。从卡组把1只「鬼计」怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_NO_TURN_RESET)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	-- ②：怪兽因对手的效果被送去墓地的场合，可以从以下效果选择1个发动。●选自己场上1只「鬼计」怪兽变成表侧守备表示或里侧守备表示。●把自己卡组最上面的1张卡作为自己场上1只「鬼计」超量怪兽的超量素材。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_POSITION+CATEGORY_MSET)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_CUSTOM+id)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCondition(s.effcon)
	e3:SetTarget(s.efftg)
	e3:SetOperation(s.effop)
	c:RegisterEffect(e3)
	-- 怪兽因对手的效果被送去墓地的场合（用于捕获送墓事件以触发②效果）。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetRange(LOCATION_FZONE)
	e4:SetCondition(s.regcon)
	e4:SetOperation(s.regop)
	c:RegisterEffect(e4)
end
-- 检索过滤函数：筛选卡组中可加入手卡的「鬼计」怪兽
function s.thfilter(c)
	return c:IsSetCard(0x8d) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 检索效果e2的目标函数：检查卡组是否存在可检索的「鬼计」怪兽，声明加入手卡操作信息并在场上注册已使用标记提示
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查己方卡组中是否存在满足s.thfilter条件的「鬼计」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置当前连锁的操作信息：声明将从己方卡组把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	e:GetHandler():RegisterFlagEffect(id+o,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,4))
end
-- 检索效果e2的效果处理函数：确认场地卡仍在连锁中后，从卡组选1只「鬼计」怪兽加入手卡并给对手确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	if not e:GetHandler():IsRelateToChain() then return end
	-- 发送选择要加入手卡的卡片提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从己方卡组选择1只满足条件的「鬼计」怪兽
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		-- 将选中的怪兽卡片组加入己方手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对手玩家展示确认加入手卡的「鬼计」怪兽
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 送墓事件过滤函数：判断卡片是否为因对手玩家的效果而被送去墓地的怪兽
function s.cfilter(c,tp)
	return c:IsType(TYPE_MONSTER) and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp
end
-- 监听效果e4的触发条件函数：检查送墓事件组eg中是否存在因对手效果送墓的怪兽
function s.regcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end
-- 监听效果e4的处理函数：若当前不在连锁中则立即触发自定义事件，否则注册标记并在连锁结束时触发事件
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 判断当前是否未处于连锁处理中且不在连锁结束时点
	if Duel.GetCurrentChain()==0 and not Duel.CheckEvent(EVENT_CHAIN_END) then
		-- 立即向全场抛出与当前卡绑定的自定义事件EVENT_CUSTOM+id
		Duel.RaiseEvent(c,EVENT_CUSTOM+id,re,r,rp,ep,ev)
	elseif c:GetFlagEffect(id)==0 then
		c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1)
		-- 在连锁结束时派发自定义事件并执行②效果：从以下效果选择1个发动。●选自己场上1只「鬼计」怪兽变成表侧守备表示或里侧守备表示。●把自己卡组最上面的1张卡作为自己场上1只「鬼计」超量怪兽的超量素材。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_CHAIN_END)
		e1:SetLabelObject(c)
		e1:SetOperation(s.raiseop)
		-- 向场上注册在连锁结束时触发的临时持续效果e1
		Duel.RegisterEffect(e1,tp)
	end
end
-- 连锁结束回调处理函数：若存在待触发标记则重置标记并抛出自定义事件，随后销毁自身临时效果
function s.raiseop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetLabelObject()
	if c:GetFlagEffect(id)>0 then
		c:ResetFlagEffect(id)
		-- 在连锁结束时抛出自定义事件EVENT_CUSTOM+id以触发②效果
		Duel.RaiseEvent(c,EVENT_CUSTOM+id,re,r,rp,ep,ev)
	end
	e:Reset()
end
-- 触发效果e3的发动条件函数：判断自定义事件卡片组eg中是否包含自身
function s.effcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsContains(e:GetHandler())
end
-- 表示形式变更过滤函数：筛选「鬼计」怪兽中可变为守备表示（表侧攻击/里侧守备可转表侧守备，表侧守备可盖放）的怪兽
function s.posfilter(c)
	if not c:IsSetCard(0x8d) then return false end
	if c:IsPosition(POS_FACEUP_ATTACK+POS_FACEDOWN_DEFENSE) then return c:IsCanChangePosition() end
	return c:IsPosition(POS_FACEUP_DEFENSE) and c:IsCanTurnSet()
end
-- 超量素材补充对象过滤函数：筛选己方场上表侧表示、不受本效果影响的「鬼计」超量怪兽
function s.matfilter(c,e)
	return c:IsFaceup() and c:IsSetCard(0x8d) and c:IsType(TYPE_XYZ) and not c:IsImmuneToEffect(e)
end
-- 二选一效果e3的目标函数：判断两个选项的可用性并让玩家在发动时选择其一，同时动态设定对应的Category和OperationInfo
function s.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查选项1是否可行：己方怪兽区存在可改变表示形式的「鬼计」怪兽
	local b1=Duel.IsExistingMatchingCard(s.posfilter,tp,LOCATION_MZONE,0,1,nil)
	-- 检查己方怪兽区是否存在表侧表示且不受本效果影响的「鬼计」超量怪兽
	local b2=Duel.IsExistingMatchingCard(s.matfilter,tp,LOCATION_MZONE,0,1,nil,e)
		-- 且检查己方卡组数量大于0（顶部有卡可作为素材）
		and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0
	if chk==0 then return b1 or b2 end
	-- 弹出选项框让玩家从可用效果中选择要发动的分支
	local op=aux.SelectFromOptions(tp,
		{b1,aux.Stringid(id,2)},
		{b2,aux.Stringid(id,3)})
	e:SetLabel(op)
	if op==1 then
		e:SetCategory(CATEGORY_POSITION+CATEGORY_MSET)
		-- 当选择分支1时，设置当前连锁的操作信息为改变己方怪兽区1只怪兽的表示形式
		Duel.SetOperationInfo(0,CATEGORY_POSITION,nil,1,tp,LOCATION_MZONE)
	elseif op==2 then
		e:SetCategory(0)
	end
end
-- 二选一效果e3的效果处理函数：根据所选分支分别执行变更「鬼计」怪兽表示形式，或将卡组顶1张卡叠放为「鬼计」超量怪兽素材
function s.effop(e,tp,eg,ep,ev,re,r,rp)
	local op=e:GetLabel()
	if op==1 then
		-- 分支1处理时发送选择要改变表示形式怪兽的提示消息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
		-- 从己方怪兽区选择1只满足表示形式变更条件的「鬼计」怪兽
		local g=Duel.SelectMatchingCard(tp,s.posfilter,tp,LOCATION_MZONE,0,1,1,nil)
		local tc=g:GetFirst()
		if not tc then return end
		-- 对选中的怪兽显示对象提示动画
		Duel.HintSelection(g)
		local pos=0
		if not tc:IsPosition(POS_FACEUP_DEFENSE) then pos=POS_FACEUP_DEFENSE end
		if tc:IsFaceup() and tc:IsCanTurnSet() then pos=pos|POS_FACEDOWN_DEFENSE end
		-- 让玩家在可选守备表示形式（表侧守备或里侧守备）中选择并改变该怪兽的表示形式
		Duel.ChangePosition(tc,Duel.SelectPosition(tp,tc,pos))
	elseif op==2 then
		-- 分支2处理时获取己方卡组最上方的1张卡
		local g=Duel.GetDecktopGroup(tp,1)
		-- 检查己方怪兽区是否仍存在符合条件的「鬼计」超量怪兽且卡组顶有卡，不满足则中止处理
		if not Duel.IsExistingMatchingCard(s.matfilter,tp,LOCATION_MZONE,0,1,nil,e) or #g==0 then return end
		-- 禁用下一次操作后的洗切卡组检查，以免暴露或打乱卡组顶操作
		Duel.DisableShuffleCheck()
		if g:GetFirst():IsCanOverlay() then
			-- 发送选择表侧表示「鬼计」超量怪兽的提示消息
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
			-- 从己方怪兽区选择1只作为叠放对象的「鬼计」超量怪兽
			local sg=Duel.SelectMatchingCard(tp,s.matfilter,tp,LOCATION_MZONE,0,1,1,nil,e)
			-- 对选中的超量怪兽显示对象提示动画
			Duel.HintSelection(sg)
			-- 将己方卡组顶的1张卡作为超量素材叠放到选中的「鬼计」超量怪兽下面
			Duel.Overlay(sg:GetFirst(),g)
		else
			-- 若卡组顶的卡因规则无法作为超量素材叠放，则按规则将其送去墓地
			Duel.SendtoGrave(g,REASON_RULE)
		end
	end
end
