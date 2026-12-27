--原石の鳴獰
-- 效果：
-- ①：支付2000基本分，宣言1个通常怪兽的卡名才能发动。直到对方回合结束时，自己的宣言的通常怪兽以及自己的「原石」怪兽不会被战斗破坏。自己场上没有怪兽存在的场合，可以再把宣言的1只通常怪兽从卡组守备表示特殊召唤。
-- ②：对方把怪兽召唤的场合，把墓地的这张卡除外，以自己的场上·墓地1只通常怪兽为对象才能发动。持有比那只怪兽低的攻击力的场上1只怪兽除外。
local s,id,o=GetID()
-- 初始化卡片效果，注册发动效果e1及墓地诱发效果e2（注：e2存在重复SetProperty覆盖、缺少CATEGORY_REMOVE等问题）
function s.initial_effect(c)
	-- ①：支付2000基本分，宣言1个通常怪兽的卡名才能发动。直到对方回合结束时，自己的宣言的通常怪兽以及自己的「原石」怪兽不会被战斗破坏。自己场上没有怪兽存在的场合，可以再把宣言的1只通常怪兽从卡组守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：对方把怪兽召唤的场合，把墓地的这张卡除外，以自己的场上·墓地1只通常怪兽为对象才能发动。持有比那只怪兽低的攻击力的场上1只怪兽除外。（注：该效果注册时重复SetProperty覆盖了EFFECT_FLAG_DELAY，且漏写SetCategory(CATEGORY_REMOVE)）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetRange(LOCATION_GRAVE)
	-- [缺陷 YGO323] 重复调用e2:SetProperty直接覆盖了第17行的EFFECT_FLAG_DELAY（ocgcore不会自动合并），导致e2失去“场合”型不误时特性，对方召唤后若在连锁处理中等情况下可能错失发动时机；应合并为e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)。
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCondition(s.rmcon)
	-- 设置e2的发动代价为将墓地的这张卡除外（aux.bfgcost）
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.rmtg)
	e2:SetOperation(s.rmop)
	c:RegisterEffect(e2)
end
-- 定义e1的发动代价函数：检查并支付2000点基本分
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时点检查玩家是否能够支付2000点基本分
	if chk==0 then return Duel.CheckLPCost(tp,2000) end
	-- 让发动玩家支付2000点基本分作为代价
	Duel.PayLPCost(tp,2000)
end
-- 定义e1的对象与发动处理准备函数：宣言1个通常怪兽（含「混沌战士」等特殊通常卡名过滤5405694）的卡名并设置操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 提示发动玩家宣言一个卡名
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CODE)  --"请宣言一个卡名"
	getmetatable(e:GetHandler()).announce_filter={TYPE_MONSTER,OPCODE_ISTYPE,TYPE_NORMAL,OPCODE_ISTYPE,5405694,OPCODE_ISCODE,OPCODE_OR,OPCODE_AND}
	-- 让玩家按过滤条件（怪兽且为通常怪兽，或卡号为5405694）宣言一个卡名
	local ac=Duel.AnnounceCard(tp,table.unpack(getmetatable(e:GetHandler()).announce_filter))
	-- 将宣言的卡号ac作为当前连锁的目标参数记录
	Duel.SetTargetParam(ac)
	-- 设置当前连锁包含宣言卡名的操作信息
	Duel.SetOperationInfo(0,CATEGORY_ANNOUNCE,nil,0,tp,0)
	-- 设置当前连锁包含从自己卡组特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 定义战破抗性适用范围过滤器：卡名为「原石」系列，或卡号等于宣言卡号且为通常怪兽
function s.ptfilter(e,c)
	return c:IsSetCard(0x1b9) or (c:IsCode(e:GetLabel()) and c:IsType(TYPE_NORMAL))
end
-- 定义卡组特召过滤器：卡号等于宣言卡号、为通常怪兽且可表侧守备表示特殊召唤
function s.smfilter(c,e,tp,code)
	return c:IsCode(code) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE) and c:IsType(TYPE_NORMAL)
end
-- 定义e1的效果处理函数：注册直到对方回合结束时的战破抗性全局效果，并在自己场上无怪兽时可选从卡组特召宣言的通常怪兽
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁的目标参数中获取发动时宣言的卡号
	local code=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
	-- 直到对方回合结束时，自己的宣言的通常怪兽以及自己的「原石」怪兽不会被战斗破坏。自己场上没有怪兽存在的场合，可以再把宣言的1只通常怪兽从卡组守备表示特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	-- [缺陷 YGO334] 全局效果e1通过Duel.RegisterEffect注册，仅响应RESET_PHASE/RESET_CHAIN等全局重置标志，RESET_EVENT+RESETS_STANDARD对全局效果无效会被引擎忽略；应去掉无效标志改为e1:SetReset(RESET_PHASE+PHASE_END+RESET_OPPO_TURN)。
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_OPPO_TURN)
	e1:SetTarget(s.ptfilter)
	e1:SetValue(1)
	e1:SetLabel(code)
	-- 向发动玩家tp注册全局永续效果e1
	Duel.RegisterEffect(e1,tp)
	-- 检查效果处理时自己怪兽区域是否没有怪兽存在
	if Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0
		-- 检查自己卡组中是否存在符合条件的宣言通常怪兽可供特殊召唤
		and Duel.IsExistingMatchingCard(s.smfilter,tp,LOCATION_DECK,0,1,nil,e,tp,code)
		-- 询问玩家是否要将宣言的通常怪兽从卡组特殊召唤
		and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then  --"是否要把宣言的怪兽特殊召唤？"
			-- 提示玩家选择要特殊召唤的怪兽
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			-- 从自己卡组中选择1只符合条件的宣言通常怪兽
			local g=Duel.SelectMatchingCard(tp,s.smfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp,code)
			if g:GetCount()>0 then
				-- 将选中的怪兽以表侧守备表示特殊召唤到自己场上
				Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
			end
	end
end
-- 定义e2触发条件过滤器：怪兽为表侧表示且由对方玩家通常召唤
function s.rmcfilter(c,tp)
	return c:IsFaceup() and c:IsSummonPlayer(1-tp)
end
-- 定义e2的发动条件函数：本次召唤成功的怪兽群中存在对方表侧表示召唤的怪兽
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.rmcfilter,1,nil,tp)
end
-- 定义e2的对象怪兽过滤器：表侧表示通常怪兽，且场上存在攻击力低于它的表侧表示可除外怪兽
function s.rmfilter1(c,tp)
	-- 判断该卡是否为通常怪兽且表侧表示，并存在攻击力低于其当前攻击力的场上可除外怪兽
	return c:IsType(TYPE_NORMAL) and c:IsFaceup() and Duel.IsExistingMatchingCard(s.rmfilter2,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,c:GetAttack())
end
-- 定义待除外怪兽过滤器：表侧表示、当前攻击力低于给定值atk且可被除外
function s.rmfilter2(c,atk)
	return c:IsFaceup() and c:GetAttack()<atk and c:IsAbleToRemove()
end
-- 定义e2的发动对象与操作信息函数：从自己场上·墓地优先从场上选取1只符合条件的通常怪兽作为对象
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE+LOCATION_GRAVE) and chkc:IsControler(tp) and s.rmfilter1(chkc,tp) end
	-- 发动检查自己场上·墓地是否存在符合条件且可作为对象的通常怪兽
	if chk==0 then return Duel.IsExistingTarget(s.rmfilter1,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil,tp) end
	-- 提示玩家选择卡片
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)  --"请选择"
	-- 优先从场上（不足时从墓地）选择1只满足rmfilter1的自己怪兽作为对象
	aux.SelectTargetFromFieldFirst(tp,s.rmfilter1,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,1,nil,tp)
	-- 设置当前连锁包含除外1张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,0,0)
end
-- 定义e2的效果处理函数：校验对象仍有效后，从双方场上选取1只攻击力低于对象当前攻击力的表侧表示怪兽除外
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中仍与效果有联系的第一个对象怪兽
	local tc=Duel.GetTargetsRelateToChain():GetFirst()
	-- 确认对象怪兽仍为表侧表示怪兽，且场上存在攻击力低于其当前攻击力的可除外表侧怪兽
	if tc and tc:IsFaceup() and tc:IsType(TYPE_MONSTER) and Duel.IsExistingMatchingCard(s.rmfilter2,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,tc:GetAttack()) then
		-- 提示玩家选择要除外的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 从双方场上选择1只攻击力低于对象攻击力的表侧表示可除外怪兽
		local g=Duel.SelectMatchingCard(tp,s.rmfilter2,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,tc:GetAttack())
		if g:GetCount()>0 then
			-- 向双方展示被选中准备除外的怪兽（不取对象提示）
			Duel.HintSelection(g)
			-- [缺陷 YGO402] 将选中的怪兽表侧除外；但e2注册时漏写了e2:SetCategory(CATEGORY_REMOVE)，虽在rmtg设置了SetOperationInfo，依赖Effect.IsHasCategory(CATEGORY_REMOVE)的判定/提示仍无法识别该效果含除外处理，应在e2初始化时补上。
			Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
		end
	end
end
