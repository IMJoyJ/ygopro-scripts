--青き眼の祈り
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：丢弃1张手卡才能发动。除「青色眼睛的祈祷」外的1张有「青眼白龙」的卡名记述的魔法·陷阱卡和1只光属性·1星调整从卡组加入手卡。
-- ②：把墓地的这张卡除外，以自己场上1只「青眼白龙」为对象才能发动。从额外卡组把1只「青眼」怪兽当作攻击力上升400的装备魔法卡使用给作为对象的怪兽装备。
local s,id,o=GetID()
-- 初始化卡片效果：登记「青眼白龙」卡名记述，并注册发动检索效果与墓地除外装备效果
function s.initial_effect(c)
	-- 为这张卡添加「青眼白龙」的卡名记述信息
	aux.AddCodeList(c,89631139)
	-- 这个卡名的①②的效果1回合各能使用1次。①：丢弃1张手卡才能发动。除「青色眼睛的祈祷」外的1张有「青眼白龙」的卡名记述的魔法·陷阱卡和1只光属性·1星调整从卡组加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"检索"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外，以自己场上1只「青眼白龙」为对象才能发动。从额外卡组把1只「青眼」怪兽当作攻击力上升400的装备魔法卡使用给作为对象的怪兽装备。（注：未设置 SetCategory(CATEGORY_EQUIP)，可能影响依赖分类的连锁/AI判定）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"装备"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	-- 将墓地的这张卡表侧除外作为发动代价（cost）
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.eqtg)
	e2:SetOperation(s.eqop)
	c:RegisterEffect(e2)
end
-- 效果①的发动代价：检查并丢弃1张除自身外的手卡
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己手卡中是否存在至少1张除这张卡以外可以丢弃的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,c) end
	-- 让玩家从手卡中选择1张卡作为代价丢弃
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD,nil)
end
-- 卡组检索过滤函数1：筛选符合条件的有「青眼白龙」记述的魔法·陷阱卡，并确保卡组同时存在符合条件的光属性·1星调整
function s.thfilter1(c,tp)
	-- 要求卡名不是「青色眼睛的祈祷」、文本记述有「青眼白龙」、属于魔法或陷阱卡且可以加入手卡
	return not c:IsCode(id) and aux.IsCodeListed(c,89631139) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
		-- 并确保卡组中除该卡之外还存在至少1只满足 thfilter2 条件的光属性·1星调整
		and Duel.IsExistingMatchingCard(s.thfilter2,tp,LOCATION_DECK,0,1,c)
end
-- 卡组检索过滤函数2：筛选可以加入手卡的1星、光属性调整怪兽
function s.thfilter2(c)
	return c:IsLevel(1) and c:IsType(TYPE_TUNER) and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsAbleToHand()
end
-- 效果①的发动条件检查与操作信息登记：确认卡组同时存在可检索的魔陷与调整，并登记从卡组将2张卡加入手卡的操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查卡组中是否存在满足 thfilter1（且连带满足 thfilter2）的卡片组合
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter1,tp,LOCATION_DECK,0,1,nil,tp) end
	-- 登记操作信息：预计从自己卡组将2张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_DECK)
end
-- 效果①的处理：从卡组分别选择1张符合条件的魔法·陷阱卡和1只光属性·1星调整一起加入手卡并向对方展示
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 提示自己玩家选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从卡组选择1张满足 thfilter1 条件（记述有「青眼白龙」的魔陷）的卡
	local tc=Duel.SelectMatchingCard(tp,s.thfilter1,tp,LOCATION_DECK,0,1,1,nil,tp):GetFirst()
	-- 确认已选到魔法·陷阱卡，且卡组中除该卡外仍存在可加入手卡的光属性·1星调整
	if tc and Duel.IsExistingMatchingCard(s.thfilter2,tp,LOCATION_DECK,0,1,tc) then
		-- 再次提示自己玩家选择要加入手卡的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 从卡组除刚选的魔陷外选择1只满足 thfilter2 条件的光属性·1星调整
		local g=Duel.SelectMatchingCard(tp,s.thfilter2,tp,LOCATION_DECK,0,1,1,tc)
		g:AddCard(tc)
		-- 将选出的2张卡一起加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的2张卡向对方确认
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 装备对象过滤函数：筛选自己场上表侧表示的「青眼白龙」
function s.tgfilter(c)
	return c:IsFaceup() and c:IsCode(89631139)
end
-- 装备卡过滤函数：筛选额外卡组的「青眼」怪兽（缺陷：漏写 not c:IsForbidden() 校验，被禁止令等宣告的怪兽仍会被当作合法装备候选）
function s.eqfilter(c)
	return c:IsSetCard(0xdd) and c:IsType(TYPE_MONSTER)
end
-- 效果②的发动检查与取对象：检查魔法与陷阱区域有空位、场上有合法「青眼白龙」、额外卡组有可装备的「青眼」怪兽
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.tgfilter(chkc) end
	-- 检查自己魔法与陷阱区域是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己怪兽区域是否存在可成为对象的表侧表示「青眼白龙」
		and Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 检查自己额外卡组是否存在满足 eqfilter 的「青眼」怪兽
		and Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_EXTRA,0,1,nil) end
	-- 提示自己玩家选择要装备的对象怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 选择自己场上1只表侧表示的「青眼白龙」作为效果对象
	Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 效果②的处理：从额外卡组选择1只「青眼」怪兽作为攻击力上升400的装备魔法卡装备给对象「青眼白龙」
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 确认对象怪兽仍与效果关联、处于表侧表示，且自己魔法与陷阱区域仍有空位
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		-- 提示自己玩家选择要装备的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		-- 从自己额外卡组选择1只满足 eqfilter 条件的「青眼」怪兽
		local g=Duel.SelectMatchingCard(tp,s.eqfilter,tp,LOCATION_EXTRA,0,1,1,nil)
		local ec=g:GetFirst()
		if ec then
			-- 将选出的额外卡组怪兽作为装备魔法卡装备给对象（真实缺陷 YGO382：上游 eqfilter 及此处均未检查 not c:IsForbidden()，而 ocgcore 的 field::equip（operations.cpp:1364）不检查 STATUS_FORBIDDEN，导致被禁止令宣告的「青眼」怪兽仍可被置入场上装备，违背官方裁定 fid=14185/14310；应在 eqfilter 中补充 not c:IsForbidden()）
			if not Duel.Equip(tp,ec,tc) then return end
			-- 当作装备魔法卡使用给作为对象的怪兽装备（为装备卡赋予仅限装备给该对象怪兽的装备限制效果）
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetLabelObject(tc)
			e1:SetValue(s.eqlimit)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			ec:RegisterEffect(e1)
			-- 攻击力上升400（为装备卡赋予使装备怪兽攻击力上升400的装备效果）
			local e2=Effect.CreateEffect(e:GetHandler())
			e2:SetType(EFFECT_TYPE_EQUIP)
			e2:SetCode(EFFECT_UPDATE_ATTACK)
			e2:SetValue(400)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			ec:RegisterEffect(e2)
		end
	end
end
-- 装备限制判定函数：只允许装备给发动时记录的对象怪兽
function s.eqlimit(e,c)
	return c==e:GetLabelObject()
end
