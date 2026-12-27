--帝王の策略
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：从卡组把「帝王的策略」以外的1张「帝王」魔法·陷阱卡送去墓地。
-- ②：这张卡被除外的场合，以对方场上1只表侧表示怪兽为对象才能发动。属性和那只怪兽相同而攻击力2400/守备力1000的1只怪兽从自己的卡组·墓地加入手卡。那之后，以下效果可以适用。
-- ●进行「雷帝 扎博尔格」「冰帝 美比乌斯」「炎帝 泰斯塔罗斯」「地帝 格兰玛格」「风帝 莱扎」「邪帝 盖乌斯」的其中1只的召唤。
local s,id,o=GetID()
-- 卡片效果初始化函数：注册卡名关联列表以及①从卡组堆墓「帝王」魔陷、②除外时取对象检索并可选召唤指定帝王怪兽的效果
function s.initial_effect(c)
	-- 登记卡文记载的6张「帝王」怪兽卡号（冰帝、邪帝、炎帝、雷帝、地帝、风帝）用于关联检索
	aux.AddCodeList(c,4929256,9748752,26205777,51945556,60229110,73125233)
	-- ①：从卡组把「帝王的策略」以外的1张「帝王」魔法·陷阱卡送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"送去墓地"
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：这张卡被除外的场合，以对方场上1只表侧表示怪兽为对象才能发动。属性和那只怪兽相同而攻击力2400/守备力1000的1只怪兽从自己的卡组·墓地加入手卡。那之后，以下效果可以适用。●进行「雷帝 扎博尔格」「冰帝 美比乌斯」「炎帝 泰斯塔罗斯」「地帝 格兰玛格」「风帝 莱扎」「邪帝 盖乌斯」的其中1只的召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"检索"
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_REMOVE)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
-- ①效果送墓过滤函数：卡组中「帝王的策略」以外且可送去墓地的「帝王」魔法·陷阱卡
function s.filter(c)
	return c:IsSetCard(0xbe) and c:IsType(TYPE_SPELL+TYPE_TRAP) and not c:IsCode(id) and c:IsAbleToGrave()
end
-- ①效果的目标处理：确认卡组存在符合条件的「帝王」魔陷卡并声明送墓操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查时确认自己卡组存在至少1张符合条件的「帝王」魔法·陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置当前连锁的操作信息：从自己卡组将1张卡送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- ①效果的处理函数：从卡组选择1张「帝王的策略」以外的「帝王」魔法·陷阱卡送去墓地
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家自己选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家自己从自己卡组选择1张符合条件的「帝王」魔法·陷阱卡
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果原因将选中的卡送去墓地
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
-- ②效果检索/回收过滤函数：攻击力2400/守备力1000、与指定属性相同且可加入手卡的怪兽
function s.thfilter(c,att)
	return c:IsAttack(2400) and c:IsDefense(1000) and c:IsAttribute(att)
		and c:IsAbleToHand()
end
-- ②效果对象过滤函数：表侧表示且自己卡组或墓地存在与其同属性的攻击力2400/守备力1000可加入手卡的怪兽
function s.tgfilter(c,tp)
	local att=c:GetAttribute()
	-- 检查卡片是否表侧表示，以及自己卡组或墓地是否存在可检索/回收的同属性目标怪兽
	return c:IsFaceup() and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,att)
end
-- ②效果的目标处理：选择对方场上1只符合条件的表侧表示怪兽作为对象并声明加入手卡操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷 YGO304】对象转移校验 if chkc then 缺少位置限定 chkc:IsLocation(LOCATION_MZONE)，与下方 Duel.IsExistingTarget / Duel.SelectTarget 限定的对方怪兽区域不一致；若遭遇暗迁士等转移对象的效果，可能将对象非法转至其他区域的表侧表示卡。应改为 if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and s.tgfilter(chkc,tp) end。
	if chkc then return s.tgfilter(chkc,tp) and chkc:IsControler(1-tp) end
	-- 发动检查时确认对方怪兽区域存在至少1只符合条件的可成为对象的表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(s.tgfilter,tp,0,LOCATION_MZONE,1,nil,tp) end
	-- 提示玩家自己选择要作为对象的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家自己从对方怪兽区域选择1只符合条件的表侧表示怪兽作为对象
	local g=Duel.SelectTarget(tp,s.tgfilter,tp,0,LOCATION_MZONE,1,1,nil,tp)
	-- 设置当前连锁的操作信息：从自己卡组或墓地将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
-- ②效果追加召唤过滤函数：可进行通常召唤的6只指定「帝王」怪兽之一
function s.sumfilter(c)
	return c:IsSummonable(true,nil) and c:IsCode(4929256,9748752,26205777,51945556,60229110,73125233)
end
-- ②效果的处理函数：依据对象怪兽当前属性从自己卡组或墓地将1只攻击力2400/守备力1000的同属性怪兽加入手卡并展示，之后可选择进行指定6只帝王之一的召唤
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象怪兽
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToChain() or not tc:IsType(TYPE_MONSTER) or not tc:IsFaceup() then return end
	local att=tc:GetAttribute()
	-- 提示玩家自己选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家自己从自己卡组或墓地选择1只同属性且攻击力2400/守备力1000的怪兽（应用王家长眠之谷过滤）
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,att)
	-- 若选中卡片并成功以效果原因加入手卡，则继续执行展示与可选召唤处理
	if g:GetCount()>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
		-- 向对方玩家展示加入手卡的卡
		Duel.ConfirmCards(1-tp,g)
		-- 获取自己手卡与场上当前可进行通常召唤的指定6只帝王怪兽
		local sumg=Duel.GetMatchingGroup(s.sumfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,nil)
		-- 若存在可召唤的指定帝王怪兽，询问玩家是否适用追加召唤效果
		if sumg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否进行召唤？"
			-- 提示玩家自己选择要召唤的怪兽
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)  --"请选择要召唤的卡"
			local sc=sumg:Select(tp,1,1,nil):GetFirst()
			if sc then
				-- 中断当前效果，使之后的召唤处理视为不同时处理
				Duel.BreakEffect()
				-- 在召唤前洗切自己手卡以隐藏手卡顺序信息
				Duel.ShuffleHand(tp)
				-- 忽略通常召唤次数限制，对选中的指定帝王怪兽进行召唤
				Duel.Summon(tp,sc,true,nil)
			end
		end
	end
end
