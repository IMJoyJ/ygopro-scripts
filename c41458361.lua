--魔救の輝跡
-- 效果：
-- 包含同调怪兽的效果怪兽2只
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡连接召唤的场合或者这张卡所连接区有怪兽特殊召唤的场合，以自己的场上·墓地1只怪兽为对象才能发动。把持有和那只怪兽相同等级的1只「奇石衍生物」（岩石族·光·攻/守0）在自己场上特殊召唤。
-- ②：这张卡以外的场上的怪兽的效果发动时才能发动。那只怪兽回到卡组最上面。
local s,id,o=GetID()
-- 注册卡片效果入口：添加连接召唤手续、苏生限制，并注册①效果的两个触发分支（自身连接召唤与连接端特殊召唤）以及②效果
function s.initial_effect(c)
	-- 设置连接召唤手续：要求2只效果怪兽作为素材，并附带至少包含1只同调怪兽的组合检查函数 s.lcheck
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkType,TYPE_EFFECT),2,2,s.lcheck)
	c:EnableReviveLimit()
	-- 包含同调怪兽的效果怪兽2只 这个卡名的①②的效果1回合各能使用1次。①：这张卡连接召唤的场合或者这张卡所连接区有怪兽特殊召唤的场合，以自己的场上·墓地1只怪兽为对象才能发动。把持有和那只怪兽相同等级的1只「奇石衍生物」（岩石族·光·攻/守0）在自己场上特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_TOKEN+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.tkcon1)
	e1:SetTarget(s.tktg)
	e1:SetOperation(s.tkop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.tkcon2)
	c:RegisterEffect(e2)
	-- ②：这张卡以外的场上的怪兽的效果发动时才能发动。那只怪兽回到卡组最上面。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"回到卡组"
	e3:SetCategory(CATEGORY_TODECK)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.tdcon)
	e3:SetTarget(s.tdtg)
	e3:SetOperation(s.tdop)
	c:RegisterEffect(e3)
end
-- 连接素材组合检查函数：确认素材组中至少包含1只同调怪兽
function s.lcheck(g,lc)
	return g:IsExists(Card.IsLinkType,1,nil,TYPE_SYNCHRO)
end
-- ①效果分支1发动条件：确认这张卡是以连接召唤方式特殊召唤成功的
function s.tkcon1(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
-- 连接区怪兽过滤函数：检查某只怪兽是否包含在当前连接指向的卡片组 lg 中
function s.cfilter(c,lg)
	return lg:IsContains(c)
end
-- ①效果分支2发动条件：检查事件组 eg 中是否有怪兽特殊召唤到了这张卡的连接区
function s.tkcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 【脚本缺陷/YGO396】仅通过 GetLinkedGroup() 检查当前仍在场上的被连接卡，未配合 GetLinkedZone 与 GetPreviousSequence/GetPreviousControler 检查召唤后立刻离场的怪兽；若怪兽特召至连接区后立刻离场（如彼岸自爆等场景），eg 中的卡已不在 GetLinkedGroup() 内，会导致本场合型诱发效果漏触发
	local lg=e:GetHandler():GetLinkedGroup()
	return eg:IsExists(s.cfilter,1,nil,lg)
end
-- 目标过滤函数：检查是否为表侧表示（含墓地公开）且等级1以上的怪兽，并确认玩家可特殊召唤同等级的「奇石衍生物」
function s.tfilter(c,tp)
	return c:IsFaceupEx() and c:IsLevelAbove(1)
		-- 检查玩家是否可以特殊召唤1只持有目标怪兽相同等级的「奇石衍生物」（岩石族·光属性·攻/守0）
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id+o,0,TYPES_TOKEN_MONSTER,0,0,c:GetLevel(),RACE_ROCK,ATTRIBUTE_LIGHT)
end
-- ①效果目标选择与检查函数：处理对象转移校验并确认怪兽区有空位及场上·墓地存在合法目标
function s.tktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE+LOCATION_GRAVE) and s.tfilter(chkc,tp) end
	-- 检查自己怪兽区域是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己场上·墓地是否存在至少1只满足条件的怪兽作为对象
		and Duel.IsExistingTarget(s.tfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil,tp) end
	-- 向玩家发送选择效果对象的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 优先从场上（不足则从墓地）选择1只满足条件的怪兽作为效果对象
	aux.SelectTargetFromFieldFirst(tp,s.tfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,1,nil,tp)
	-- 登记效果操作信息：涉及生成1只衍生物
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 登记效果操作信息：涉及特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- ①效果处理函数：复检对象与空位后生成「奇石衍生物」并以表侧表示特殊召唤，将其等级变更为与对象怪兽相同
function s.tkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的第一个对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 确认对象怪兽仍与当前连锁相关联、处于表侧表示状态（墓地公开卡也为表侧），且自己怪兽区仍有空位
	if tc:IsRelateToChain() and tc:IsFaceup() and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 再次确认玩家当前仍可特殊召唤持有该对象怪兽等级的「奇石衍生物」
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id+o,0,TYPES_TOKEN_MONSTER,0,0,tc:GetLevel(),RACE_ROCK,ATTRIBUTE_LIGHT) then
		-- 创建1只「奇石衍生物」（id+o）卡片实例
		local token=Duel.CreateToken(tp,id+o)
		-- 以分解步骤将该衍生物表侧表示特殊召唤到自己场上
		Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP)
		-- 把持有和那只怪兽相同等级的1只「奇石衍生物」（岩石族·光·攻/守0）在自己场上特殊召唤。 ②：这张卡以外的场上的怪兽的效果发动时才能发动。那只怪兽回到卡组最上面。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetValue(tc:GetLevel())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		token:RegisterEffect(e1,true)
		-- 完成衍生物的特殊召唤步骤并结算召唤事件
		Duel.SpecialSummonComplete()
	end
end
-- ②效果发动条件：确认发动的是这张卡以外的、处于场上且与该连锁相关联的怪兽的效果
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local rc=re:GetHandler()
	return rc:IsOnField() and rc:IsRelateToEffect(re) and re:IsActiveType(TYPE_MONSTER) and c~=rc
end
-- ②效果目标检查函数：确认发动效果的怪兽能否回到卡组并登记回卡组的操作信息
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return re:GetHandler():IsAbleToDeck() end
	-- 登记效果操作信息：预计将发动效果的怪兽（eg）送回卡组
	Duel.SetOperationInfo(0,CATEGORY_TODECK,eg,1,0,0)
end
-- ②效果处理函数：确认该怪兽仍与原连锁关联且在怪兽区域时，将其送回持有者卡组最上面
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	if rc:IsRelateToChain(ev) and rc:IsLocation(LOCATION_MZONE) then
		-- 将发动效果的怪兽以效果原因送回持有者卡组最上面（SEQ_DECKTOP）
		Duel.SendtoDeck(rc,nil,SEQ_DECKTOP,REASON_EFFECT)
	end
end
