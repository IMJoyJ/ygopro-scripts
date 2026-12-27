--サイコ・オムニバスター
-- 效果：
-- 调整＋调整以外的念动力族怪兽1只以上
-- ①：每次对方把卡的效果在场上发动，支付2000基本分，宣言1个卡的种类（怪兽·魔法·陷阱）才能发动（这个回合，不能为这个卡名的这个效果发动而宣言相同的卡的种类）。把对方手卡随机1张确认。那是宣言的种类的场合，以下效果适用。
-- ●这个回合，这张卡不会被宣言的种类的效果破坏。
-- ●确认的卡直到结束阶段表侧除外。
local s,id,o=GetID()
-- 注册卡片初始效果：添加同调召唤手续、苏生限制及①效果
function s.initial_effect(c)
	-- 添加同调召唤手续：调整＋调整以外的念动力族怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(Card.IsRace,RACE_PSYCHO),1)
	c:EnableReviveLimit()
	-- ①：每次对方把卡的效果在场上发动，支付2000基本分，宣言1个卡的种类（怪兽·魔法·陷阱）才能发动（这个回合，不能为这个卡名的这个效果发动而宣言相同的卡的种类）。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(s.rmcon)
	e1:SetCost(s.rmcost)
	e1:SetTarget(s.rmtg)
	e1:SetOperation(s.rmop)
	c:RegisterEffect(e1)
end
-- ①效果发动条件：检查对方是否在场上发动了卡的效果，且自身未处于战斗破坏确定状态
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取触发连锁序号 ev 的效果的发动位置
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	return bit.band(loc,LOCATION_ONFIELD)~=0 and rp==1-tp
		and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
end
-- ①效果发动代价：检查并支付2000基本分
function s.rmcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查己方是否能支付2000基本分
	if chk==0 then return Duel.CheckLPCost(tp,2000) end
	-- 支付2000基本分作为代价
	Duel.PayLPCost(tp,2000)
end
-- ①效果对象与宣言处理：检查本回合未宣言过的种类并让玩家宣言，记录已宣言标记并设置除外操作信息
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本回合是否未宣言过怪兽卡（通过玩家标识 id 判断）
	local b1=Duel.GetFlagEffect(tp,id)==0
	-- 检查本回合是否未宣言过魔法卡（通过玩家标识 id+o 判断）
	local b2=Duel.GetFlagEffect(tp,id+o)==0
	-- 检查本回合是否未宣言过陷阱卡（通过玩家标识 id+o*2 判断）
	local b3=Duel.GetFlagEffect(tp,id+o*2)==0
	-- 发动前检查存在本回合尚未宣言过的卡种类，且对方手卡至少有1张
	if chk==0 then return (b1 or b2 or b3) and Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)~=0 end
	local op=0
	if b1 or b2 or b3 then
		-- 从本回合尚未宣言过的卡种类中弹出选项供玩家宣言（1050怪兽/1051魔法/1052陷阱）
		op=aux.SelectFromOptions(tp,
			{b1,1050,TYPE_MONSTER},
			{b2,1051,TYPE_SPELL},
			{b3,1052,TYPE_TRAP})
	end
	e:SetLabel(op)
	if op==TYPE_MONSTER then
		-- 若宣言怪兽，为玩家注册持续至回合结束的标识 id，记录本回合已宣言过怪兽
		Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
	elseif op==TYPE_SPELL then
		-- 若宣言魔法，为玩家注册持续至回合结束的标识 id+o，记录本回合已宣言过魔法
		Duel.RegisterFlagEffect(tp,id+o,RESET_PHASE+PHASE_END,0,1)
	elseif op==TYPE_TRAP then
		-- 若宣言陷阱，为玩家注册持续至回合结束的标识 id+o*2，记录本回合已宣言过陷阱
		Duel.RegisterFlagEffect(tp,id+o*2,RESET_PHASE+PHASE_END,0,1)
	end
	-- 设置除外操作信息：预计除外对方手卡，数量因需先确认种类不确定故设为0
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,0,1-tp,LOCATION_HAND)
end
-- ①效果处理：随机选对方1张手卡确认，若种类与宣言一致则赋予自身抗效破并中断后将该卡直到结束阶段表侧除外，最后洗切对方手卡
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取触发连锁的玩家 ep（即对方）的手卡作为卡片组
	local g=Duel.GetFieldGroup(ep,LOCATION_HAND,0)
	if g:GetCount()==0 then return end
	local sg=g:RandomSelect(ep,1)
	-- 将随机选出的1张对方手卡展示给己方确认
	Duel.ConfirmCards(tp,sg)
	if sg:GetFirst():IsType(e:GetLabel()) then
		if c:IsRelateToChain() then
			-- ●这个回合，这张卡不会被宣言的种类的效果破坏。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
			e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			e1:SetRange(LOCATION_MZONE)
			e1:SetLabel(e:GetLabel())
			e1:SetValue(s.efilter)
			c:RegisterEffect(e1)
			-- 中断效果处理，使赋予效破抗性与后续除外对方手卡视为不同时处理
			Duel.BreakEffect()
		end
		-- 将确认的对方手卡以效果方式表侧除外，若除外成功则继续注册返回手卡处理
		if Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)~=0 then
			local tc=sg:GetFirst()
			local fid=c:GetFieldID()
			tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1,fid)
			-- ●确认的卡直到结束阶段表侧除外。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			e1:SetCode(EVENT_PHASE+PHASE_END)
			e1:SetCountLimit(1)
			e1:SetLabel(fid)
			e1:SetReset(RESET_PHASE+PHASE_END)
			e1:SetLabelObject(tc)
			e1:SetCondition(s.retcon)
			e1:SetOperation(s.retop)
			-- 在全局注册一个持续到回合结束的连续效果，用于在结束阶段将除外的卡送回对方手卡
			Duel.RegisterEffect(e1,tp)
		end
	end
	-- 洗切对方手卡
	Duel.ShuffleHand(1-tp)
end
-- 效破抗性过滤函数：按效果所有者的卡片种类（re:GetOwner():IsType）是否与宣言种类一致进行判定
function s.efilter(e,re)
	return re:GetOwner():IsType(e:GetLabel())
end
-- 结束阶段回收条件：检查被除外的卡是否仍带有与本次效果对应的 fieldID 标识，否则重置并销毁该延迟效果
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc:GetFlagEffectLabel(id)==e:GetLabel() then
		return true
	else
		e:Reset()
		return false
	end
end
-- 结束阶段回收操作：将暂时除外的那张卡加入对方手卡
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 以效果原因将记录的被除外卡片加入对方（1-tp）手卡
	Duel.SendtoHand(tc,1-tp,REASON_EFFECT)
end
