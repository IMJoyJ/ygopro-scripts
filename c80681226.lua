--サイキック・ウェーブ
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：自己场上有机械族怪兽存在的场合，从手卡·卡组把1只「人造人-念力震慑者」送去墓地才能发动。给与对方600伤害。
-- ②：自己主要阶段把墓地的这张卡除外，以自己墓地1只机械族怪兽为对象才能发动。从卡组把1只「人造人」怪兽送去墓地，作为对象的怪兽加入手卡。这个效果在这张卡送去墓地的回合不能发动。
function c80681226.initial_effect(c)
	-- 注册卡文记载的关联卡名：77585513（「人造人-念力震慑者」）
	aux.AddCodeList(c,77585513)
	-- ①：自己场上有机械族怪兽存在的场合，从手卡·卡组把1只「人造人-念力震慑者」送去墓地才能发动。给与对方600伤害。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(c80681226.condition)
	e1:SetCost(c80681226.cost)
	e1:SetTarget(c80681226.target)
	e1:SetOperation(c80681226.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：自己主要阶段把墓地的这张卡除外，以自己墓地1只机械族怪兽为对象才能发动。从卡组把1只「人造人」怪兽送去墓地，作为对象的怪兽加入手卡。这个效果在这张卡送去墓地的回合不能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOGRAVE+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,80681226)
	-- 设置②效果的发动条件为aux.exccon：这张卡送去墓地的回合不能发动（除非是返回墓地的情况）
	e2:SetCondition(aux.exccon)
	-- 设置②效果的发动代价为aux.bfgcost：将墓地的这张卡除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c80681226.thtg)
	e2:SetOperation(c80681226.thop)
	c:RegisterEffect(e2)
end
-- 筛选器：判断卡片c是否为表侧表示的机械族怪兽
function c80681226.cfilter(c)
	return c:IsRace(RACE_MACHINE) and c:IsFaceup()
end
-- 定义①效果的发动条件函数：自己场上需存在表侧表示的机械族怪兽
function c80681226.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区域是否存在至少1只表侧表示的机械族怪兽
	return Duel.IsExistingMatchingCard(c80681226.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 筛选器：判断卡片c是否为卡名「人造人-念力震慑者」(77585513)且能作为代价送去墓地
function c80681226.costfilter(c)
	return c:IsCode(77585513) and c:IsAbleToGraveAsCost()
end
-- 定义①效果的发动代价函数：检查并选择手卡或卡组中1只「人造人-念力震慑者」送去墓地
function c80681226.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查手卡或卡组中是否存在满足代价条件的「人造人-念力震慑者」
	if chk==0 then return Duel.IsExistingMatchingCard(c80681226.costfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil) end
	-- 让玩家从手卡或卡组中选择1只「人造人-念力震慑者」
	local g=Duel.SelectMatchingCard(tp,c80681226.costfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil)
	-- 将选中的「人造人-念力震慑者」作为代价送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- 定义①效果的对象设定函数：设置伤害对象玩家为对方（1-tp）、伤害数值为600并登记操作信息
function c80681226.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为对方（1-tp）
	Duel.SetTargetPlayer(1-tp)
	-- 将当前连锁的对象参数设置为600（伤害值）
	Duel.SetTargetParam(600)
	-- 登记操作信息：预计给与对方（1-tp）600点效果伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,600)
end
-- 定义①效果的处理函数：读取连锁记录的玩家和伤害值并执行效果伤害
function c80681226.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁记录的对象玩家p与伤害数值d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果原因给与玩家p数值为d的伤害
	Duel.Damage(p,d,REASON_EFFECT)
end
-- 筛选器：用于筛选卡组中可作为②效果送墓目标的「人造人」(0xbc)卡片（注：缺少TYPE_MONSTER判定，详见第55行注释）
function c80681226.dfilter(c)
	-- 【真实脚本边界缺陷/YGO264】卡文②明确限定从卡组送墓1只「人造人」“怪兽”，但此处仅判定c:IsSetCard(0xbc) and c:IsAbleToGrave()而遗漏了c:IsType(TYPE_MONSTER)；一旦卡池存在或后续扩充「人造人」(0xbc)字段的魔法·陷阱卡，将会把非怪兽卡误判为合法选项并允许错误送墓，正确写法应补充c:IsType(TYPE_MONSTER)
	return c:IsSetCard(0xbc) and c:IsAbleToGrave()
end
-- 筛选器：判断卡片c是否为能加入手卡的机械族怪兽
function c80681226.thfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsRace(RACE_MACHINE) and c:IsAbleToHand()
end
-- 定义②效果的对象校验与发动检查部分：校验墓地机械族怪兽对象合法性，并确认墓地存在可取对象机械族怪兽且卡组存在满足dfilter的卡
function c80681226.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c80681226.thfilter(chkc) end
	-- 检查自己墓地是否存在至少1只能成为对象并加入手卡的机械族怪兽
	if chk==0 then return Duel.IsExistingTarget(c80681226.thfilter,tp,LOCATION_GRAVE,0,1,nil)
		-- 同时检查自己卡组是否存在至少1只满足dfilter（应为「人造人」怪兽，现缺少TYPE_MONSTER检查）的卡
		and Duel.IsExistingMatchingCard(c80681226.dfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 向自己发送选择提示：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己墓地选择1只机械族怪兽作为②效果的对象
	local g=Duel.SelectTarget(tp,c80681226.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 登记操作信息：预计从自己卡组把1张卡送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
	-- 登记操作信息：预计将对象卡g（1张）加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- 定义②效果的处理函数：从卡组选1只「人造人」卡送去墓地，确认实际送入墓地且对象怪兽仍与效果有关联后将其加入手卡
function c80681226.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果发动时选择的墓地机械族怪兽对象tc
	local tc=Duel.GetFirstTarget()
	-- 向自己发送选择提示：请选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己卡组选择1只满足dfilter条件的卡
	local g=Duel.SelectMatchingCard(tp,c80681226.dfilter,tp,LOCATION_DECK,0,1,1,nil)
	-- 若选出了卡且成功以效果送去墓地、且该卡目前确实位于墓地
	if #g>0 and Duel.SendtoGrave(g,REASON_EFFECT)>0 and g:GetFirst():IsLocation(LOCATION_GRAVE)
		and tc:IsRelateToEffect(e) then
		-- 将与本效果仍有关联的对象怪兽tc加入手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
