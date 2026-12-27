--おすすめ軍貫握り
-- 效果：
-- ①：1回合1次，把手卡1只「舍利军贯」给对方观看才能发动。给这张卡放置1个指示物，额外卡组1只「军贯」超量怪兽给对方观看，对方宣言1个在「军贯」超量怪兽有卡名记述的除「舍利军贯」以外的「军贯」怪兽的卡名。自己把对方宣言的卡从卡组加入手卡。不能加入的场合，这张卡回到持有者卡组。
-- ②：这张卡被对方破坏的场合发动。对方支付这张卡放置的指示物数量×500基本分。
local s,id,o=GetID()
-- 初始化卡片效果：开启指示物 0x66 许可、初始化「军贯」卡名表，并注册永续魔法发动 e1、①效果 e2、离场前记录指示物数的辅助效果 e3 与②效果 e4
function s.initial_effect(c)
	c:EnableCounterPermit(0x66)
	-- 【LUA102误报说明】此处并非缺失 API，而是本卡在 initial_effect 中动态挂载到 aux 表的自定义全局缓存 aux.SushipMentionsTable，硬编码收录被「军贯」超量怪兽记述的除「舍利军贯」外3只「军贯」怪兽卡号（61027400 鲑鱼子军贯、78362751 银鱼军贯、42377643 海胆军贯）；注：将来若新增记述其他「军贯」怪兽的超量卡，需同步维护此表
	aux.SushipMentionsTable=aux.SushipMentionsTable or {61027400,78362751,42377643}
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 【效果】①：1回合1次，把手卡1只「舍利军贯」给对方观看才能发动。给这张卡放置1个指示物，额外卡组1只「军贯」超量怪兽给对方观看，对方宣言1个在「军贯」超量怪兽有卡名记述的除「舍利军贯」以外的「军贯」怪兽的卡名。自己把对方宣言的卡从卡组加入手卡。不能加入的场合，这张卡回到持有者卡组。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_COUNTER+CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCost(s.cost)
	e2:SetTarget(s.target)
	e2:SetOperation(s.operation)
	c:RegisterEffect(e2)
	-- 【效果】②：这张卡被对方破坏的场合发动（辅助登记：在离场前 EVENT_LEAVE_FIELD_P 不可被无效地记录这张卡放置的 0x66 指示物数量到 e4 的 Label，供破坏后结算基本分支付使用）。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_LEAVE_FIELD_P)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetOperation(s.regop)
	c:RegisterEffect(e3)
	-- 【效果】②：这张卡被对方破坏的场合发动。对方支付这张卡放置的指示物数量×500基本分。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_DESTROYED)
	e4:SetCondition(s.plpcon)
	e4:SetOperation(s.plpop)
	c:RegisterEffect(e4)
	e3:SetLabelObject(e4)
end
-- 发动代价过滤函数 s.cfilter：检查卡片是否为卡号 24639891（「舍利军贯」）且当前未处于公开状态
function s.cfilter(c)
	return c:IsCode(24639891) and not c:IsPublic()
end
-- ①效果代价函数 s.cost：检查手卡是否存在未公开的「舍利军贯」，发动时选1张给对方观看并洗切手卡
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价检查阶段：确认自己手卡中是否存在至少1只未公开的「舍利军贯」
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 向玩家发出选择提示：请选择给对方确认的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	-- 从自己手卡选择1只未公开的「舍利军贯」
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND,0,1,1,nil)
	-- 将所选「舍利军贯」展示给对方确认
	Duel.ConfirmCards(1-tp,g)
	-- 展示完毕后洗切自己的手卡
	Duel.ShuffleHand(tp)
end
-- 展示额外卡组怪兽的过滤函数 s.rfilter：检查卡片是否为未公开的「军贯」（0x166）超量怪兽
function s.rfilter(c)
	return c:IsSetCard(0x166) and c:IsType(TYPE_XYZ) and not c:IsPublic()
end
-- ①效果对象/发动检查函数 s.target：确认额外卡组存在可展示的「军贯」超量怪兽，并登记给这张卡放置1个指示物的操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查阶段：确认自己额外卡组是否存在至少1只未公开的「军贯」超量怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.rfilter,tp,LOCATION_EXTRA,0,1,nil) end
	-- 设置操作信息：预计给这张卡自身放置1个 0x66 指示物
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,e:GetHandler(),1,tp,0x66)
end
-- 卡组检索过滤函数 s.filter：检查卡片是否与对方宣言的卡名 code 相同且可以加入手卡
function s.filter(c,code)
	return c:IsCode(code) and c:IsAbleToHand()
end
-- ①效果处理函数 s.operation：先给这张卡放置1个指示物并展示额外卡组1只「军贯」超量怪兽，再让对方按卡名列表宣言卡名，最后从自己卡组检索该卡加入手卡或将这张卡洗回持有者卡组
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:AddCounter(0x66,1) then return end
	-- 向玩家发出选择提示：请选择给对方确认的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	-- 从自己额外卡组选择1只未公开的「军贯」超量怪兽
	local g=Duel.SelectMatchingCard(tp,s.rfilter,tp,LOCATION_EXTRA,0,1,1,nil)
	if #g==0 then return end
	-- 将所选「军贯」超量怪兽展示给对方确认
	Duel.ConfirmCards(1-tp,g)
	local nt={}
	-- 【LUA102误报说明】遍历 initial_effect 中已动态挂载的 aux.SushipMentionsTable，将各「军贯」怪兽卡号与 OPCODE_ISCODE、OPCODE_OR 拼装为宣言过滤表达式供 Duel.AnnounceCard 使用（运行时合法，但硬编码表需随新卡维护）
	for i,n in ipairs(aux.SushipMentionsTable) do
		table.insert(nt,n)
		table.insert(nt,OPCODE_ISCODE)
		if i>1 then table.insert(nt,OPCODE_OR) end
	end
	-- 让对方玩家在构造的过滤条件 nt 限定范围内宣言1个「军贯」怪兽卡名
	local code=Duel.AnnounceCard(1-tp,table.unpack(nt))
	-- 以卡片提示动画向自己（控制者）显示对方所宣言的卡名
	Duel.Hint(HINT_CARD,tp,code)
	-- 向玩家发出选择提示：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组中最多选择1张与对方宣言卡名相同且可加入手卡的卡
	local tc=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil,code):GetFirst()
	if tc then
		-- 若找到了宣言的卡，将其按效果加入自己手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		-- 将加入手卡的那张卡展示给对方确认
		Duel.ConfirmCards(1-tp,tc)
	elseif c:IsRelateToEffect(e) then
		-- 若卡组中不存在可加入手卡的宣言卡片且这张卡仍与效果关联，则将这张卡洗回持有者卡组
		Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
-- 离场前辅助处理函数 s.regop：读取这张卡当前放置的 0x66 指示物数量，并存入绑定的 LabelObject（效果 e4）的 Label 中
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	local ct=e:GetHandler():GetCounter(0x66)
	e:GetLabelObject():SetLabel(ct)
end
-- ②效果发动条件函数 s.plpcon：检查这张卡原控制者是否为自己、是否因破坏而离场，且破坏原因玩家为对方
function s.plpcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousControler(tp) and c:IsReason(REASON_DESTROY) and c:GetReasonPlayer()==1-tp
end
-- ②效果处理函数 s.plpop：按 e4 记录的指示物数量计算 ×500 的基本分，并在数值大于0且对方基本分足够时令对方支付
function s.plpop(e,tp,eg,ep,ev,re,r,rp)
	local val=e:GetLabel()*500
	-- 若需支付的数值大于0且对方当前基本分不低于该数值，则令对方支付对应基本分
	if val>0 and Duel.GetLP(1-tp)>=val then Duel.PayLPCost(1-tp,val) end
end
