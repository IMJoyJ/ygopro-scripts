--R.B.バルカンロケット
-- 效果：
-- 自己场上的表侧表示怪兽不存在的场合或者只有「奏悦机组」怪兽的场合，这张卡可以从手卡特殊召唤。自己对「奏悦机组 火神火箭」的这个方法的特殊召唤1回合只能有1次。
-- 这张卡在「奏悦机组」连接怪兽所连接区存在的场合：可以支付1000基本分，以对方场上最多2张卡为对象；那些卡破坏。这张卡破坏。给与对方这个效果破坏的卡的数量×500的伤害。「奏悦机组 火神火箭」的这个效果1回合只能使用1次。
-- 
local s,id,o=GetID()
-- 注册卡片c的全部效果：e1为①方法的特殊召唤规则，e2为②的破坏并给予伤害的起动效果。
function s.initial_effect(c)
	-- 这个卡名的①的方法的特殊召唤1回合只能有1次，①：自己场上的表侧表示怪兽不存在的场合或者只有「反叛曲机器人」怪兽的场合，这张卡可以从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.spcon)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：这张卡是和「反叛曲机器人」连接怪兽连接状态的场合，支付1000基本分，以对方场上最多2张卡为对象才能发动。那些卡以及这张卡破坏，给与对方破坏数量×500伤害。 [缺陷/YGO402：e2的SetCategory仅写了CATEGORY_DESTROY，漏写了CATEGORY_DAMAGE，与destg内登记的SetOperationInfo(0,CATEGORY_DAMAGE,...)不一致；应改为CATEGORY_DESTROY+CATEGORY_DAMAGE]
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"破坏"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.descon)
	e2:SetCost(s.descost)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
end
-- 定义过滤函数：筛选表侧表示且卡名不带有「反叛曲机器人」（0x1cf）的怪兽。
function s.cfilter(c)
	return c:IsFaceup() and not c:IsSetCard(0x1cf)
end
-- ①方法的特殊召唤条件函数：检查自己怪兽区有空位，且自己场上不存在非「反叛曲机器人」的表侧表示怪兽。
function s.spcon(e,c)
	if c==nil then return true end
	-- 检查这张卡的控制者的主要怪兽区/怪兽区是否至少有1个可用空格。
	return Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0
		-- 检查自己场上是否不存在表侧表示的非「反叛曲机器人」怪兽。
		and not Duel.IsExistingMatchingCard(s.cfilter,c:GetControler(),LOCATION_MZONE,0,1,nil)
end
-- 定义过滤函数：筛选表侧表示、卡名带有「反叛曲机器人」（0x1cf）且为连接怪兽的卡。
function s.ecfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1cf) and c:IsType(TYPE_LINK)
end
-- ②效果的发动条件函数：收集双方场上所有表侧表示「反叛曲机器人」连接怪兽所连接区的卡片组，判定是否包含这张卡。
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取双方场上所有表侧表示「反叛曲机器人」连接怪兽。
	local lg=Duel.GetMatchingGroup(s.ecfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	local lg2=Group.CreateGroup()
	-- 遍历每只满足条件的「反叛曲机器人」连接怪兽，合并其所连接区的卡片组。
	for lc in aux.Next(lg) do
		lg2:Merge(lc:GetLinkedGroup())
	end
	return lg2 and lg2:IsContains(e:GetHandler())
end
-- ②效果的代价函数：检查并支付1000基本分。
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动玩家是否能支付1000基本分。
	if chk==0 then return Duel.CheckLPCost(tp,1000) end
	-- 让发动玩家支付1000基本分。
	Duel.PayLPCost(tp,1000)
end
-- ②效果的目标处理函数：选取对方场上1至2张卡为对象，连同自身一起登记破坏与效果伤害的操作信息。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_ONFIELD) and chkc:IsControler(1-tp) end
	-- 发动条件检查：确认对方场上至少存在1张可作为对象的卡。
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向发动玩家发送选择提示信息：“请选择要破坏的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家选择对方场上1至2张卡并将其设为当前连锁的对象。
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,2,nil)
	g:AddCard(e:GetHandler())
	-- 登记当前连锁的破坏操作信息：预计破坏所选对象卡与这张卡自身（合计#g张）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
	-- 登记当前连锁的伤害操作信息：预计给与对方#g×500点效果伤害（CATEGORY_DAMAGE）。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,#g*500)
end
-- ②效果的处理函数：获取仍与连锁保持联系的对象卡，若自身也与连锁保持联系则一并加入破坏组，破坏后按实际破坏数量给予对方×500伤害。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁中所有仍与效果保持联系的对象卡片组。
	local tg=Duel.GetTargetsRelateToChain()
	if c:IsRelateToChain() then
		tg:AddCard(c)
	end
	-- 若待破坏卡片组非空，则将其以效果原因破坏并判断是否至少成功破坏了1张。
	if tg:GetCount()>0 and Duel.Destroy(tg,REASON_EFFECT)~=0 then
		-- 获取上一次Duel.Destroy操作实际成功破坏的卡片数量。
		local dam=Duel.GetOperatedGroup():GetCount()
		if dam>0 then
			-- 给予对方玩家实际破坏数量×500点的效果伤害。 [缺陷/YGO402：确认属真实脚本缺陷，所属效果e2的SetCategory(CATEGORY_DESTROY)漏写了CATEGORY_DAMAGE。虽然destg已调用Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,#g*500)，但e2自身未声明CATEGORY_DAMAGE会导致依赖Effect:IsHasCategory判定伤害效果的相关机制漏判；正确思路是将e2的SetCategory改为CATEGORY_DESTROY+CATEGORY_DAMAGE]
			Duel.Damage(1-tp,dam*500,REASON_EFFECT)
		end
	end
end
