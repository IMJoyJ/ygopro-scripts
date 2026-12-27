--射敵
-- 效果：
-- ①：丢弃1张手卡，以对方场上1只持有等级的怪兽为对象才能发动。掷1次骰子，出现的数目的以下效果适用。
-- ●比作为对象的怪兽的等级大的场合：作为对象的怪兽破坏。那之后，可以把原本等级和那只怪兽相同的1只怪兽从卡组加入手卡。这个回合，自己不能把「射敌」的①的效果发动。
-- ●作为对象的怪兽的等级以下的场合：作为对象的怪兽的等级下降1星。
local s,id,o=GetID()
-- 初始化「射敌」：注册永续魔法卡发动空效果e1，以及丢弃手卡取对象掷骰子的起动效果e2（注意：e2漏写了CATEGORY_DICE，详见第15行）
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：丢弃1张手卡，以对方场上1只持有等级的怪兽为对象才能发动。掷1次骰子，出现的数目的以下效果适用。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	-- 【真缺陷 / YGO316】发动型效果e2的Operation（s.desop）调用了Duel.TossDice(tp,1)，但SetCategory仅写了CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_DESTROY，漏掉了CATEGORY_DICE，导致依赖CATEGORY_DICE检测的效果无法识别本效果。应补上CATEGORY_DICE
	e2:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(s.descon)
	e2:SetCost(s.descost)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
end
-- 效果e2的发动条件：检查玩家本回合是否未适用过「射敌」的禁止再次发动标记
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前玩家的id标记效果数量是否为0
	return Duel.GetFlagEffect(tp,id)==0
end
-- 效果e2的发动代价：检查手卡是否有可丢弃的卡并在发动时丢弃1张
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡是否存在至少1张可以丢弃的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	-- 让玩家选择并丢弃1张手卡作为发动代价
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- 过滤函数：判断卡是否为表侧表示且等级在1以上的怪兽（注：函数名desilter为原脚本小拼写瑕疵）
function s.desilter(c)
	return c:IsFaceup() and c:IsLevelAbove(1)
end
-- 效果e2的Target与chkc对象转移校验函数：限定对象为对方怪兽区表侧持有等级的怪兽
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and s.desilter(chkc)
		and chkc~=e:GetHandler() end
	-- 检查对方怪兽区是否存在满足desilter条件的可选对象怪兽
	if chk==0 then return Duel.IsExistingTarget(s.desilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向自己提示选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 从对方怪兽区选择1只持有等级的表侧怪兽作为对象
	Duel.SelectTarget(tp,s.desilter,tp,0,LOCATION_MZONE,1,1,nil)
end
-- 检索过滤函数：判断卡的等级是否等于lv且可以加入手卡
function s.thfilter(c,lv)
	return c:IsLevel(lv) and c:IsAbleToHand()
end
-- 效果e2的处理函数：掷1次骰子，若点数大于对象等级则破坏之并可选检索同原本等级怪兽、且本回合禁止再发动；若点数小于等于对象等级则令其等级下降1星
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁作为对象的对方怪兽
	local tc=Duel.GetFirstTarget()
	-- 让玩家tp掷1次骰子，将结果存入dc
	local dc=Duel.TossDice(tp,1)
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsType(TYPE_MONSTER) then
		if dc>tc:GetLevel() then
			-- 若骰子点数大于对象等级，则以效果破坏对象怪兽；若破坏成功则继续检查检索
			if Duel.Destroy(tc,REASON_EFFECT)~=0 then
				local lv=tc:GetOriginalLevel()
				-- 若被破坏怪兽的原本等级lv大于0且卡组存在等级为lv的可加入手卡的卡
				if lv>0 and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,lv)
					-- 询问玩家是否要把卡组中原本等级相同的怪兽加入手卡
					and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then  --"是否把怪兽加入手卡？"
					-- 向自己提示选择要加入手卡的卡
					Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
					-- 从自己卡组选择1只等级为lv且可加入手卡的卡
					local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,lv)
					if g:GetCount()>0 then
						-- 中断当前效果，使破坏与检索加入手卡视为不同时处理
						Duel.BreakEffect()
						-- 将所选的卡以效果加入自己手卡
						Duel.SendtoHand(g,nil,REASON_EFFECT)
						-- 向对方展示确认所加入手卡的卡
						Duel.ConfirmCards(1-tp,g)
					end
				end
			end
			-- 为自己注册本回合结束时重置的FlagEffect，用于阻止本回合再次发动「射敌」①效果
			Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
			-- 这个回合，自己不能把「射敌」的①的效果发动。（客户端提示效果）
			local e1=Effect.CreateEffect(c)
			e1:SetDescription(aux.Stringid(id,2))  --"这个回合，自己不能把「射敌」的①的效果发动"
			e1:SetType(EFFECT_TYPE_FIELD)
			e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
			e1:SetTargetRange(1,0)
			e1:SetReset(RESET_PHASE+PHASE_END)
			-- 将用于客户端显示限制提示的字段效果e1注册给玩家tp
			Duel.RegisterEffect(e1,tp)
		elseif tc:IsLevelAbove(dc) then
			-- ●作为对象的怪兽的等级以下的场合：作为对象的怪兽的等级下降1星。
			local e1=Effect.CreateEffect(c)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_LEVEL)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(-1)
			tc:RegisterEffect(e1)
		end
	end
end
