--災誕の呪眼
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从卡组把1只「咒眼」怪兽和1张「咒眼」魔法·陷阱卡送去墓地才能发动。从卡组把1张「咒眼」装备魔法卡加入手卡。这个回合，每次自己把「咒眼」卡以外的卡的效果发动让自己失去500基本分。
-- ②：自己对「咒眼」连接怪兽的连接召唤成功的场合，把墓地的这张卡除外才能发动。从自己墓地选1张「咒眼」装备魔法卡给自己场上1只「咒眼」连接怪兽装备。
local s,id,o=GetID()
-- 注册卡片初始化效果：e1对应①效果（发动堆墓检索并附带烧血誓约），e2对应②效果（墓地除外装备）
function s.initial_effect(c)
	-- ①：从卡组把1只「咒眼」怪兽和1张「咒眼」魔法·陷阱卡送去墓地才能发动。从卡组把1张「咒眼」装备魔法卡加入手卡。（这个卡名的①②的效果1回合各能使用1次。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：自己对「咒眼」连接怪兽的连接召唤成功的场合，把墓地的这张卡除外才能发动。从自己墓地选1张「咒眼」装备魔法卡给自己场上1只「咒眼」连接怪兽装备。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.eqcon)
	-- 设置②效果的发动代价为将墓地的本卡除外（aux.bfgcost）
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.eqtg)
	e2:SetOperation(s.eqop)
	c:RegisterEffect(e2)
end
-- 堆墓代价过滤函数：「咒眼」（0x129）字段且能作为代价送去墓地
function s.tgfilter(c)
	return c:IsSetCard(0x129) and c:IsAbleToGraveAsCost()
end
-- 检索过滤函数：「咒眼」（0x129）装备魔法卡且能加入手卡
function s.thfilter(c)
	return c:IsSetCard(0x129) and c:IsType(TYPE_EQUIP) and c:IsAbleToHand()
end
-- 代价组合检查函数：2张卡须为1只怪兽和1张魔陷，且除这两张外卡组仍有可检索的「咒眼」装备魔法
function s.gcheck(g,tp)
	-- 使用aux.gfcheck校验所选2张卡分别属于怪兽与魔法·陷阱卡
	return aux.gfcheck(g,Card.IsType,TYPE_MONSTER,TYPE_SPELL+TYPE_TRAP)
		-- 确保将这2张卡送墓后，卡组仍存在至少1张可加入手卡的「咒眼」装备魔法
		and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,g)
end
-- ①效果的Cost函数：检查并从卡组选择1只「咒眼」怪兽和1张「咒眼」魔陷送去墓地
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己卡组所有满足tgfilter的「咒眼」卡片组g
	local g=Duel.GetMatchingGroup(s.tgfilter,tp,LOCATION_DECK,0,nil)
	if chk==0 then return g:CheckSubGroup(s.gcheck,2,2,tp) end
	-- 向控制者tp发送选择送墓卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local sg=g:SelectSubGroup(tp,s.gcheck,false,2,2,tp)
	-- 将选中的2张「咒眼」卡片作为代价（REASON_COST）送去墓地
	Duel.SendtoGrave(sg,REASON_COST)
end
-- ①效果的Target函数：配合e:IsCostChecked()跳过重复检查或检查卡组存在可检索目标
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:IsCostChecked()
		-- 非代价检查路径下验证卡组存在至少1张可检索的「咒眼」装备魔法
		or Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置当前连锁的操作信息：从自己卡组将1张卡加入手卡（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果的Operation函数：检索1张「咒眼」装备魔法加入手卡，并注册本回合发动非咒眼卡效果时失去500LP的持续效果
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向控制者tp发送选择加入手卡的卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让控制者tp从自己卡组选择1张满足thfilter的卡片
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的「咒眼」装备魔法以效果原因加入持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方确认刚刚加入手卡的卡片
		Duel.ConfirmCards(1-tp,g)
	end
	-- 这个回合，每次自己把「咒眼」卡以外的卡的效果发动让自己失去500基本分。（同时包含后续②效果相关函数定义）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAIN_SOLVED)
	e1:SetOperation(s.lpop)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将失去LP的持续效果e1注册给控制者tp直至回合结束
	Duel.RegisterEffect(e1,tp)
end
-- 连锁处理结束时的回调：若发动者是自己且效果来源不是「咒眼」（0x129）卡则扣除500基本分
function s.lpop(e,tp,eg,ep,ev,re,r,rp)
	if rp==tp and not re:GetHandler():IsSetCard(0x129) then
		-- 将控制者tp的当前基本分减少500
		Duel.SetLP(tp,Duel.GetLP(tp)-500)
	end
end
-- ②效果触发怪兽过滤函数：自己连接召唤成功的「咒眼」（0x129）连接怪兽
function s.cfilter(c,tp)
	return c:IsType(TYPE_LINK) and c:IsSetCard(0x129) and c:IsSummonType(SUMMON_TYPE_LINK) and c:IsSummonPlayer(tp)
end
-- ②效果的发动条件：eg中存在自己连接召唤成功的「咒眼」连接怪兽
function s.eqcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end
-- 装备卡过滤函数：墓地中可唯一存在于场上、未被禁止且存在合法装备目标的「咒眼」装备魔法
function s.eqfilter(c,tp)
	return c:IsSetCard(0x129) and c:IsType(TYPE_EQUIP) and c:CheckUniqueOnField(tp) and not c:IsForbidden()
		-- 检查自己怪兽区是否存在可接受该装备魔法的「咒眼」连接怪兽
		and Duel.IsExistingMatchingCard(s.eqtgfilter,tp,LOCATION_MZONE,0,1,nil,c)
end
-- 被装备怪兽过滤函数：自己场上表侧表示的「咒眼」连接怪兽且满足CheckEquipTarget
function s.eqtgfilter(c,eqc)
	return c:IsFaceup() and c:IsSetCard(0x129) and c:IsType(TYPE_LINK) and eqc:CheckEquipTarget(c)
end
-- ②效果的Target函数：检查魔法与陷阱区空位及墓地是否存在可装备的「咒眼」装备魔法
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己魔法与陷阱区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己墓地是否存在满足eqfilter的「咒眼」装备魔法
		and Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_GRAVE,0,1,nil,tp) end
	-- 【脚本缺陷 YGO384】Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,0) 第6参数误写为0而非LOCATION_GRAVE；由于王家长眠之谷（c47355498）等检测CATEGORY_LEAVE_GRAVE时严格校验第6参数是否为LOCATION_GRAVE，此写法属于死代码，无法正确触发王谷等对离墓操作的无效判定，应改为LOCATION_GRAVE
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,0)
end
-- ②效果的Operation函数：在魔陷区有空位时从自己墓地选1张「咒眼」装备魔法装备给自己场上1只「咒眼」连接怪兽
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时再次检查自己魔法与陷阱区是否至少有1个空位
	if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		-- 向控制者tp发送选择要装备的「咒眼」装备魔法的提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		-- 【脚本缺陷 YGO384】非取对象从墓地选卡离墓装备时，不仅对应 SetTarget 漏传正确的 LOCATION_GRAVE，此处结算也漏用了 aux.NecroValleyFilter 包装（或 NecroValleyNegateCheck 校验）；在王家长眠之谷等适用时应受影响而无法将墓地卡片移出装备
		local ec=Duel.SelectMatchingCard(tp,s.eqfilter,tp,LOCATION_GRAVE,0,1,1,nil,tp):GetFirst()
		if ec then
			-- 向控制者tp发送选择要被装备的「咒眼」连接怪兽的提示信息
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
			-- 让控制者tp从自己主要怪兽区选择1只满足eqtgfilter的「咒眼」连接怪兽
			local tc=Duel.SelectMatchingCard(tp,s.eqtgfilter,tp,LOCATION_MZONE,0,1,1,nil,ec):GetFirst()
			-- 将选中的墓地装备魔法ec装备给选中的「咒眼」连接怪兽tc
			Duel.Equip(tp,ec,tc)
		end
	end
end
